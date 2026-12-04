impl outcome(kind: str, detail: str = "") -> dict[str, any] {
    return {"ok": True, "outcome": kind, "detail": detail};
}

impl answer(status: int, said: dict[str, any]) -> Response {
    return Response(status=status, ctype="application/json", body=json.dumps(said).encode());
}

impl signed(secret: str, body: bytes, signature: str) -> bool {
    if not secret or not signature.startswith("sha256=") {
        return False;
    }
    expected = "sha256=" + hmac.new(secret.encode(), body, "sha256").hexdigest();
    return hmac.compare_digest(expected, signature);
}

impl part(payload: dict[str, any], name: str) -> dict[str, any] {
    held = payload.get(name);
    if isinstance(held, dict) {
        return held;
    }
    return {};
}

impl event_kind(event: str, payload: dict[str, any]) -> str {
    if event {
        return event;
    }
    if part(payload, "sub_issue") {
        return "sub_issues";
    }
    if part(payload, "review") {
        return "pull_request_review";
    }
    if part(payload, "pull_request") {
        return "pull_request";
    }
    if part(payload, "issue") {
        return "issues";
    }
    return "";
}

impl receive(event: str, delivery: str, payload: dict[str, any]) -> dict[str, any] {
    kind = event_kind(event, payload);
    if kind == "ping" {
        return outcome("ping");
    }
    action = str(payload.get("action") or "");
    inst = int(part(payload, "installation").get("id") or 0);
    if not root_for_installation(inst) {
        log.warning(
            "webhook: no workspace holds installation "
                + str(inst)
                + " (delivery "
                + delivery
                + "); connect it from the Workspace GitHub tab",
        );
        return outcome("unknown_installation", str(inst));
    }
    touch_installation(inst, now_iso());
    bot = bot_login();
    sender = str(part(payload, "sender").get("login") or "");
    if bot and sender == bot {
        return outcome("echo", bot);
    }
    if kind not in QUEUED_EVENTS {
        return outcome("unsupported", kind + "." + action);
    }
    removed: list[dict[str, any]] = [];
    listed = payload.get("repositories_removed");
    if isinstance(listed, list) {
        for r in listed {
            if isinstance(r, dict) {
                removed.append({"full_name": str(r.get("full_name") or "")});
            }
        }
    }
    queued: dict[str, any] = {
        "event": kind,
        "action": action,
        "repository": {"full_name": str(part(payload, "repository").get("full_name") or "")},
        "sender": {"login": sender},
        "issue": part(payload, "issue"),
        "pull_request": part(payload, "pull_request"),
        "review": part(payload, "review"),
        "sub_issue": part(payload, "sub_issue"),
        "parent_issue": part(payload, "parent_issue"),
        "sub_issue_repo": part(payload, "sub_issue_repo"),
        "parent_issue_repo": part(payload, "parent_issue_repo"),
        "repositories_removed": removed,
    };
    return outcome(enqueue_delivery(inst, delivery, queued), delivery);
}

impl github_event(asked: Request) -> Response {
    if len(asked.body) > MAX_BODY_BYTES {
        return answer(413, {"ok": False, "outcome": "too_large", "detail": ""});
    }
    secret = os.environ.get("GITHUB_APP_WEBHOOK_SECRET") or "";
    if not signed(secret, asked.body, asked.headers.get("x-hub-signature-256", "")) {
        return answer(401, {"ok": False, "outcome": "bad_signature", "detail": ""});
    }
    payload: dict[str, any] = {};
    try {
        read = json.loads(asked.body.decode());
        if isinstance(read, dict) {
            payload = read;
        }
    } except Exception as e {
        log.warning("webhook: a signed delivery was not JSON: " + str(e));
        return answer(400, {"ok": False, "outcome": "not_json", "detail": ""});
    }
    return answer(
        200,
        receive(
            asked.headers.get("x-github-event", ""),
            asked.headers.get("x-github-delivery", ""),
            payload,
        ),
    );
}

impl DrainGithubEvents.drain with Root entry {
    c = connection_of(here);
    if not isinstance(c, GithubConnection) or c.installation_id == 0 {
        report not_connected();
        disengage;
    }
    counts = drain_deliveries(here, c, DRAIN_LIMIT);
    counts["ok"] = True;
    report counts;
}
