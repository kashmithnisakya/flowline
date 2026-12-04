impl outcome(kind: str, detail: str = "") -> dict[str, any] {
    return {"ok": True, "outcome": kind, "detail": detail};
}

impl GithubEvent.event_kind -> str {
    if self.event {
        return self.event;
    }
    if self.sub_issue {
        return "sub_issues";
    }
    if self.review {
        return "pull_request_review";
    }
    if self.pull_request {
        return "pull_request";
    }
    if self.issue {
        return "issues";
    }
    return "";
}

impl GithubEvent.receive with Root entry {
    kind = self.event_kind();
    if kind == "ping" {
        report outcome("ping");
        disengage;
    }
    inst = int(self.installation.get("id") or 0);
    if not root_for_installation(inst) {
        log.warning(
            "webhook: no workspace holds installation "
                + str(inst)
                + " (delivery "
                + self.delivery
                + "); connect it from the Workspace GitHub tab",
        );
        report outcome("unknown_installation", str(inst));
        disengage;
    }
    touch_installation(inst, now_iso());
    bot = bot_login();
    if bot and str(self.sender.get("login") or "") == bot {
        report outcome("echo", bot);
        disengage;
    }
    if kind not in QUEUED_EVENTS {
        report outcome("unsupported", kind + "." + self.action);
        disengage;
    }
    payload: dict[str, any] = {
        "event": kind,
        "action": self.action,
        "repository": {"full_name": str(self.repository.get("full_name") or "")},
        "sender": {"login": str(self.sender.get("login") or "")},
        "issue": self.issue,
        "pull_request": self.pull_request,
        "review": self.review,
        "sub_issue": self.sub_issue,
        "parent_issue": self.parent_issue,
        "sub_issue_repo": self.sub_issue_repo,
        "parent_issue_repo": self.parent_issue_repo,
        "repositories_removed": [
            {"full_name": str(r.get("full_name") or "")}
            for r in self.repositories_removed
            if isinstance(r, dict)
        ],
    };
    state = enqueue_delivery(inst, self.delivery, payload);
    if state == "unavailable" {
        report {"ok": False, "outcome": "unavailable", "detail": self.delivery};
        disengage;
    }
    report outcome(state, self.delivery);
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
