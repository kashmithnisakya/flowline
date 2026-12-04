impl app_id -> str {
    return os.environ.get("GITHUB_APP_ID") or "";
}

impl app_slug -> str {
    return os.environ.get("GITHUB_APP_SLUG") or "";
}

impl oauth_client -> list[str] {
    return [
        os.environ.get("GITHUB_APP_CLIENT_ID") or "",
        os.environ.get("GITHUB_APP_CLIENT_SECRET") or "",
    ];
}

impl private_key -> str {
    raw = os.environ.get("GITHUB_APP_PRIVATE_KEY") or "";
    if not raw {
        return "";
    }
    if "BEGIN" not in raw {
        try {
            raw = base64.b64decode(raw).decode("utf-8");
        } except Exception {
            return "";
        }
    }
    return raw.replace("\\n", "\n");
}

impl missing_config -> list[str] {
    gaps: list[str] = [];
    if not app_id() {
        gaps.append("GITHUB_APP_ID");
    }
    if not private_key() {
        gaps.append("GITHUB_APP_PRIVATE_KEY");
    }
    if not app_slug() {
        gaps.append("GITHUB_APP_SLUG");
    }
    pair = oauth_client();
    if not pair[0] {
        gaps.append("GITHUB_APP_CLIENT_ID");
    }
    if not pair[1] {
        gaps.append("GITHUB_APP_CLIENT_SECRET");
    }
    return gaps;
}

impl install_url(state: str) -> str {
    slug = app_slug();
    if not slug {
        return "";
    }
    return GITHUB_WEB + "/apps/" + slug + "/installations/new?state=" + state;
}

impl new_state -> str {
    return secrets.token_urlsafe(24) as str;
}

impl app_jwt -> str {
    key = private_key();
    if not key or not app_id() {
        return "";
    }
    now = int(time.time());
    payload: dict[str, any] = {"iat": now - 60, "exp": now + 540, "iss": app_id()};
    try {
        return jwt.encode(payload, key, algorithm="RS256") as str;
    } except Exception {
        return "";
    }
}

impl installation_token(installation_id: int) -> str {
    key = str(installation_id);
    now = time.time();
    cached = TOKEN_CACHE.get(key);
    if cached {
        expiry = cached["exp"] as float;
        if expiry > now + 60.0 {
            return cached["token"] as str;
        }
    }
    signed = app_jwt();
    if not signed {
        return "";
    }
    try {
        resp = requests.post(
            GITHUB_API + "/app/installations/" + key + "/access_tokens",
            headers={
                "Authorization": "Bearer " + signed,
                "Accept": "application/vnd.github+json",
                "X-GitHub-Api-Version": "2022-11-28",
            },
            timeout=10,
        );
    } except Exception {
        return "";
    }
    if (resp.status_code as int) != 201 {
        return "";
    }
    body = resp.json() as dict;
    token = str(body.get("token") or "");
    if not token {
        return "";
    }
    TOKEN_CACHE[key] = {"token": token, "exp": now + 3300.0};
    return token;
}

impl forget_installation(installation_id: int) {
    key = str(installation_id);
    if key in TOKEN_CACHE {
        TOKEN_CACHE.pop(key);
    }
}

impl bind_installation(installation_id: int, root_jid: str) -> bool {
    if installation_id <= 0 or not root_jid {
        return False;
    }
    doc = {"root_jid": root_jid, "bound_at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())};
    try {
        db = shared_store();
        if db is None {
            return False;
        }
        db.rows(
            "INSERT INTO jac_docs (collection, id, doc) "
                + "VALUES (:c, :i, CAST(:d AS jsonb)) "
                + "ON CONFLICT (collection, id) DO UPDATE SET doc = EXCLUDED.doc",
            {"c": INSTALL_INDEX, "i": str(installation_id), "d": json.dumps(doc)},
        );
        return True;
    } except Exception as e {
        log.warning("installation index: bind failed: " + str(e));
        return False;
    }
}

impl unbind_installation(installation_id: int) -> bool {
    if installation_id <= 0 {
        return False;
    }
    try {
        db = shared_store();
        if db is None {
            return False;
        }
        db.rows(
            "DELETE FROM jac_docs WHERE collection = :c AND id = :i",
            {"c": INSTALL_INDEX, "i": str(installation_id)},
        );
        drop_deliveries(installation_id);
        return True;
    } except Exception as e {
        log.warning("installation index: unbind failed: " + str(e));
        return False;
    }
}

impl release_binding(installation_id: int, root_jid: str) -> bool {
    if installation_id <= 0 or not root_jid {
        return False;
    }
    try {
        db = shared_store();
        if db is None {
            return False;
        }
        gone = db.rows(
            "DELETE FROM jac_docs WHERE collection = :c AND id = :i "
                + "AND doc->>'root_jid' = :r RETURNING id",
            {"c": INSTALL_INDEX, "i": str(installation_id), "r": root_jid},
        );
        if not gone {
            return False;
        }
        drop_deliveries(installation_id);
        return True;
    } except Exception as e {
        log.warning("installation index: release failed: " + str(e));
        return False;
    }
}

impl root_for_installation(installation_id: int) -> str {
    if installation_id <= 0 {
        return "";
    }
    try {
        db = shared_store();
        if db is None {
            return "";
        }
        rows = db.rows(
            "SELECT doc FROM jac_docs WHERE collection = :c AND id = :i",
            {"c": INSTALL_INDEX, "i": str(installation_id)},
        );
        if not rows {
            return "";
        }
        raw = rows[0][0];
        doc = raw if isinstance(raw, dict) else json.loads(str(raw));
        return str(doc.get("root_jid") or "");
    } except Exception as e {
        log.warning("installation index: lookup failed: " + str(e));
        return "";
    }
}

impl due_installations(limit: int = 0) -> list[dict[str, any]] {
    found: list[dict[str, any]] = [];
    try {
        db = shared_store();
        if db is None {
            return found;
        }
        oldest = "SELECT id, doc FROM jac_docs WHERE collection = :c "
            + "AND doc->>'root_jid' <> '' "
            + "ORDER BY COALESCE(doc->>'synced_at', doc->>'bound_at', '') ASC, id";
        args: dict[str, any] = {"c": INSTALL_INDEX};
        if limit > 0 {
            oldest += " LIMIT :n";
            args["n"] = int(limit);
        }
        rows = db.rows(oldest, args);
        for (rid, raw) in rows {
            doc = raw if isinstance(raw, dict) else json.loads(str(raw));
            key = str(rid);
            found.append({
                "installation_id": int(key) if key.isdigit() else 0,
                "root_jid": str(doc.get("root_jid") or ""),
                "bound_at": str(doc.get("bound_at") or ""),
                "webhook_seen_at": str(doc.get("webhook_seen_at") or ""),
                "synced_at": str(doc.get("synced_at") or ""),
            });
        }
    } except Exception as e {
        log.warning("installation index: listing failed: " + str(e));
    }
    return found;
}

impl bot_login -> str {
    slug = app_slug();
    return slug + "[bot]" if slug else "";
}

impl utc_stamp -> str {
    now = time.time();
    frac = int((now - int(now)) * 1000000);
    return time.strftime("%Y-%m-%dT%H:%M:%S", time.gmtime(now))
        + "."
        + str(frac).rjust(6, "0")
        + "Z";
}

impl enqueue_delivery(installation_id: int, delivery_id: str, payload: dict[str, any]) -> str {
    key = delivery_id or "local-" + secrets.token_hex(12);
    doc = {
        "installation_id": str(installation_id),
        "received_at": utc_stamp(),
        "applied_at": "",
        "outcome": "",
        "payload": payload,
    };
    try {
        db = shared_store();
        if db is None {
            return "unavailable";
        }
        rows = db.rows(
            "INSERT INTO jac_docs (collection, id, doc) "
                + "VALUES (:c, :i, CAST(:d AS jsonb)) "
                + "ON CONFLICT (collection, id) DO NOTHING RETURNING id",
            {"c": DELIVERIES, "i": key, "d": json.dumps(doc)},
        );
        return "queued" if rows else "duplicate";
    } except Exception as e {
        log.warning("deliveries: enqueue failed: " + str(e));
        return "unavailable";
    }
}

impl pending_deliveries(installation_id: int, limit: int) -> list[dict[str, any]] {
    found: list[dict[str, any]] = [];
    try {
        db = shared_store();
        if db is None {
            return found;
        }
        rows = db.rows(
            "SELECT id, doc FROM jac_docs WHERE collection = :c "
                + "AND doc->>'installation_id' = :i AND doc->>'applied_at' = '' "
                + "ORDER BY doc->>'received_at', id LIMIT "
                + str(int(limit)),
            {"c": DELIVERIES, "i": str(installation_id)},
        );
        for (rid, raw) in rows {
            doc = raw if isinstance(raw, dict) else json.loads(str(raw));
            doc["id"] = str(rid);
            found.append(doc);
        }
    } except Exception as e {
        log.warning("deliveries: read failed: " + str(e));
    }
    return found;
}

impl mark_delivered(delivery_id: str, applied_at: str, outcome: str) {
    try {
        db = shared_store();
        if db is None {
            return;
        }
        db.rows(
            "UPDATE jac_docs SET doc = doc || CAST(:p AS jsonb) "
                + "WHERE collection = :c AND id = :i",
            {
                "p": json.dumps({"applied_at": applied_at, "outcome": outcome}),
                "c": DELIVERIES,
                "i": delivery_id,
            },
        );
    } except Exception as e {
        log.warning("deliveries: mark failed: " + str(e));
    }
}

impl purge_deliveries(installation_id: int, before: str) {
    try {
        db = shared_store();
        if db is None {
            return;
        }
        db.rows(
            "DELETE FROM jac_docs WHERE collection = :c "
                + "AND doc->>'installation_id' = :i "
                + "AND doc->>'applied_at' <> '' AND doc->>'applied_at' < :b",
            {"c": DELIVERIES, "i": str(installation_id), "b": before},
        );
    } except Exception as e {
        log.warning("deliveries: purge failed: " + str(e));
    }
}

impl drop_deliveries(installation_id: int) {
    try {
        db = shared_store();
        if db is None {
            return;
        }
        db.rows(
            "DELETE FROM jac_docs WHERE collection = :c AND doc->>'installation_id' = :i",
            {"c": DELIVERIES, "i": str(installation_id)},
        );
    } except Exception as e {
        log.warning("deliveries: drop failed: " + str(e));
    }
}

impl touch_installation(installation_id: int, seen_at: str) {
    try {
        db = shared_store();
        if db is None {
            return;
        }
        db.rows(
            "UPDATE jac_docs SET doc = doc || CAST(:p AS jsonb) "
                + "WHERE collection = :c AND id = :i",
            {
                "p": json.dumps({"webhook_seen_at": seen_at}),
                "c": INSTALL_INDEX,
                "i": str(installation_id),
            },
        );
    } except Exception as e {
        log.warning("installation index: touch failed: " + str(e));
    }
}

impl note_sync_at(installation_id: int) {
    try {
        db = shared_store();
        if db is None {
            return;
        }
        db.rows(
            "UPDATE jac_docs SET doc = doc || CAST(:p AS jsonb) "
                + "WHERE collection = :c AND id = :i",
            {
                "p": json.dumps({"synced_at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())}),
                "c": INSTALL_INDEX,
                "i": str(installation_id),
            },
        );
    } except Exception as e {
        log.warning("installation index: sync stamp failed: " + str(e));
    }
}

impl installation_seen_at(installation_id: int) -> str {
    if installation_id <= 0 {
        return "";
    }
    try {
        db = shared_store();
        if db is None {
            return "";
        }
        rows = db.rows(
            "SELECT doc->>'webhook_seen_at' FROM jac_docs WHERE collection = :c AND id = :i",
            {"c": INSTALL_INDEX, "i": str(installation_id)},
        );
        return str(rows[0][0] or "") if rows else "";
    } except Exception as e {
        log.warning("installation index: seen lookup failed: " + str(e));
        return "";
    }
}

impl lease_owner -> str {
    return socket.gethostname() + ":" + str(os.getpid());
}

impl acquire_sync_lease(root_jid: str, owner: str, ttl_seconds: int) -> bool {
    if not root_jid {
        return False;
    }
    try {
        db = shared_store();
        if db is None {
            return False;
        }
        return bool(db.kv_acquire_lease(SYNC_LEASE + root_jid, ttl_seconds, owner));
    } except Exception as e {
        log.warning("sync lease: acquire failed: " + str(e));
        return False;
    }
}

impl release_sync_lease(root_jid: str, owner: str) {
    try {
        db = shared_store();
        if db is None {
            return;
        }
        db.kv_release_lease(SYNC_LEASE + root_jid, owner);
    } except Exception as e {
        log.warning("sync lease: release failed: " + str(e));
    }
}

impl list_key(repo_id: str, kind: str, state: str) -> str {
    return repo_id + ":" + kind + ":" + state;
}

impl store_repo_list(
    repo_id: str, kind: str, state: str, items: list[dict[str, any]], has_more: bool, synced_at: str
) -> bool {
    doc = {
        "repo_id": repo_id,
        "kind": kind,
        "state": state,
        "synced_at": synced_at,
        "has_more": has_more,
        "items": items,
    };
    try {
        db = shared_store();
        if db is None {
            return False;
        }
        db.rows(
            "INSERT INTO jac_docs (collection, id, doc) "
                + "VALUES (:c, :i, CAST(:d AS jsonb)) "
                + "ON CONFLICT (collection, id) DO UPDATE SET doc = EXCLUDED.doc",
            {"c": REPO_LISTS, "i": list_key(repo_id, kind, state), "d": json.dumps(doc)},
        );
        return True;
    } except Exception as e {
        log.warning("repo lists: store failed: " + str(e));
        return False;
    }
}

impl read_repo_list(repo_id: str, kind: str, state: str) -> dict[str, any] {
    nothing: dict[str, any] = {};
    if not repo_id {
        return nothing;
    }
    try {
        db = shared_store();
        if db is None {
            return nothing;
        }
        rows = db.rows(
            "SELECT doc FROM jac_docs WHERE collection = :c AND id = :i",
            {"c": REPO_LISTS, "i": list_key(repo_id, kind, state)},
        );
        if not rows {
            return nothing;
        }
        raw = rows[0][0];
        return raw if isinstance(raw, dict) else json.loads(str(raw));
    } except Exception as e {
        log.warning("repo lists: read failed: " + str(e));
        return nothing;
    }
}

impl drop_repo_lists(repo_id: str) {
    if not repo_id {
        return;
    }
    try {
        db = shared_store();
        if db is None {
            return;
        }
        db.rows(
            "DELETE FROM jac_docs WHERE collection = :c AND doc->>'repo_id' = :r",
            {"c": REPO_LISTS, "r": repo_id},
        );
    } except Exception as e {
        log.warning("repo lists: drop failed: " + str(e));
    }
}

impl clock -> float {
    return time.monotonic() as float;
}

impl safe_error(status: int, body: any) -> dict[str, any] {
    code = "request_failed";
    if status == 401 {
        code = "unauthorized";
    } elif status == 403 {
        code = "forbidden";
    } elif status == 404 {
        code = "not_found";
    } elif status == 422 {
        code = "invalid";
    }
    message = "";
    if isinstance(body, dict) {
        message = str(body.get("message") or "");
    }
    return {"ok": False, "status": status, "error": code, "message": message};
}

impl gh_request(
    token: str,
    method: str,
    path: str,
    params: dict[str, any] | None = None,
    payload: dict[str, any] | None = None,
) -> dict[str, any] {
    query: dict[str, any] = {};
    body_out: dict[str, any] = {};
    if params {
        query = params;
    }
    if payload {
        body_out = payload;
    }
    if not token {
        return {
            "ok": False,
            "status": 0,
            "error": "not_connected",
            "message": "GitHub is not connected.",
        };
    }
    headers = {
        "Authorization": "Bearer " + token,
        "Accept": "application/vnd.github+json",
        "X-GitHub-Api-Version": "2022-11-28",
    };
    try {
        if method == "POST" {
            resp = requests.post(GITHUB_API + path, headers=headers, json=body_out, timeout=10);
        } elif method == "PATCH" {
            resp = requests.patch(GITHUB_API + path, headers=headers, json=body_out, timeout=10);
        } elif method == "DELETE" {
            resp = requests.delete(GITHUB_API + path, headers=headers, timeout=10);
        } else {
            resp = requests.get(GITHUB_API + path, headers=headers, params=query, timeout=10);
        }
    } except Exception {
        return {"ok": False, "status": 0, "error": "network", "message": "Could not reach GitHub."};
    }
    status = resp.status_code as int;
    parsed: any = None;
    try {
        parsed = resp.json();
    } except Exception {
        parsed = None;
    }
    if status == 403 {
        remaining = str(resp.headers.get("X-RateLimit-Remaining") or "");
        if remaining == "0" {
            return {
                "ok": False,
                "status": 403,
                "error": "rate_limited",
                "message": "GitHub rate limit reached. Try again shortly.",
            };
        }
    }
    if status < 200 or status >= 300 {
        return safe_error(status, parsed);
    }
    return {"ok": True, "status": status, "data": parsed};
}

impl exchange_code(code: str) -> str {
    pair = oauth_client();
    if not pair[0] or not pair[1] or not code {
        return "";
    }
    try {
        resp = requests.post(
            GITHUB_WEB + "/login/oauth/access_token",
            headers={"Accept": "application/json"},
            data={"client_id": pair[0], "client_secret": pair[1], "code": code},
            timeout=10,
        );
    } except Exception {
        return "";
    }
    if (resp.status_code as int) != 200 {
        return "";
    }
    body = resp.json() as dict;
    return str(body.get("access_token") or "");
}

impl user_owns_installation(user_token: str, installation_id: int) -> dict[str, any] {
    nothing: dict[str, any] = {};
    if not user_token {
        return nothing;
    }
    result = gh_request(user_token, "GET", "/user/installations", {"per_page": 100});
    if not result["ok"] {
        return nothing;
    }
    data = result["data"];
    if not isinstance(data, dict) {
        return nothing;
    }
    rows = data.get("installations") or [];
    for row in rows {
        if not isinstance(row, dict) {
            continue;
        }
        if int(row.get("id") or 0) == installation_id {
            return row;
        }
    }
    return nothing;
}

impl sync_issue_state(holder: Root, t: Task, closed: bool, stamp: str) -> str {
    if t.gh_issue_number <= 0
        or not valid_full_name(t.gh_repo)
        or (t.gh_issue_state == "closed") == closed
    {
        return "";
    }
    if not repo_policy(holder, t.gh_repo, "auto_close") {
        return "";
    }
    access = write_access(holder);
    if not access {
        return "";
    }
    c = access[0];
    token = str(access[1]);
    where = t.gh_repo + " #" + str(t.gh_issue_number);
    want = "closed" if closed else "open";
    result = gh_request(
        token,
        "PATCH",
        "/repos/" + t.gh_repo + "/issues/" + str(t.gh_issue_number),
        {},
        {"state": want},
    );
    if not result["ok"] {
        write_failed(c, result, "issue state write-back skipped for " + where);
        return "";
    }
    item = result["data"];
    updated = str(item.get("updated_at") or "") if isinstance(item, dict) else "";
    t.gh_issue_state = want;
    if updated > t.gh_updated_at {
        t.gh_updated_at = updated;
    }
    t.gh_synced_at = stamp;
    return ("closed " if closed else "reopened ") + where;
}

impl repo_policy(holder: Root, full_name: str, policy: str) -> bool {
    for r in [holder --> [?:Repo]] {
        if r.full_name == full_name {
            return bool(getattr(r, policy, False));
        }
    }
    return False;
}

impl write_access(holder: Root) -> list[any] {
    conns = [holder --> [?:GithubConnection]];
    c = conns[0] if conns else None;
    if not isinstance(c, GithubConnection) or c.installation_id == 0 or c.status == "invalid" {
        return [];
    }
    token = installation_token(c.installation_id);
    return [c, token] if token else [];
}

impl write_failed(c: any, result: dict[str, any], what: str) {
    if result.get("error") == "unauthorized" and isinstance(c, GithubConnection) {
        c.status = "invalid";
    }
    log.warning(what + ": " + str(result.get("message") or result.get("error")));
}

impl held_label(held: list[str], name: str) -> str {
    for h in held {
        if h.lower() == name.lower() {
            return h;
        }
    }
    return "";
}

impl sync_step_labels(holder: Root, t: Task, from_id: str, to_id: str, already: str) -> str {
    if not from_id
        or from_id == to_id
        or t.gh_issue_number <= 0
        or not valid_full_name(t.gh_repo)
        or not repo_policy(holder, t.gh_repo, "label_sync")
    {
        return "";
    }
    ensure_arrows(holder);
    adding = "";
    on_pr = False;
    leaving: list[str] = [];
    for st in steps_of(holder) {
        for tr in st.transitions {
            named = tr.get("github_label", "");
            if jid(st) == from_id and tr["to"] == to_id {
                adding = named;
                on_pr = tr.get("carries", "") == "pr" and t.pr_number > 0;
            }
            if tr["to"] == from_id
                and named
                and tr.get("keep_label", "") != "yes"
                and named not in leaving
            {
                leaving.append(named);
            }
        }
    }
    writes: list[list[str]] = [];
    for gone in leaving {
        if gone.lower() == adding.lower() {
            continue;
        }
        on_its_pr = held_label(t.pr_labels, gone) if t.pr_number > 0 else "";
        if on_its_pr {
            writes.append([on_its_pr, "pr", "drop"]);
        }
        on_issue = held_label(t.gh_labels, gone);
        if on_issue {
            writes.append([on_issue, "issue", "drop"]);
        }
    }
    held = t.pr_labels if on_pr else t.gh_labels;
    if adding and adding.lower() != already.lower() and not held_label(held, adding) {
        writes.append([adding, "pr" if on_pr else "issue", "add"]);
    }
    if not writes {
        return "";
    }
    access = write_access(holder);
    if not access {
        return "";
    }
    notes: list[str] = [];
    for w in writes {
        number = t.pr_number if w[1] == "pr" else t.gh_issue_number;
        base = "/repos/" + t.gh_repo + "/issues/" + str(number) + "/labels";
        if w[2] == "add" {
            result = gh_request(str(access[1]), "POST", base, {}, {"labels": [w[0]]});
        } else {
            result = gh_request(str(access[1]), "DELETE", base + "/" + quote(w[0], safe=""));
        }
        if not result["ok"] and not (w[2] == "drop" and result.get("status") == 404) {
            write_failed(access[0], result, "label write-back skipped for " + w[0]);
            continue;
        }
        if w[1] == "pr" {
            t.pr_labels = shift_label(t.pr_labels, w[0], w[2] == "add");
        } else {
            t.gh_labels = shift_label(t.gh_labels, w[0], w[2] == "add");
        }
        notes.append(("labelled " if w[2] == "add" else "removed ") + w[0] + " on GitHub");
    }
    return " · ".join(notes);
}

impl shift_label(held: list[str], name: str, on: bool) -> list[str] {
    kept = [h for h in held if h.lower() != name.lower()];
    return kept + [name] if on else kept;
}

impl ensure_repo_labels(holder: Root, full_name: str) -> int {
    access = write_access(holder);
    if not access or not valid_full_name(full_name) {
        return -1;
    }
    ensure_arrows(holder);
    steps = steps_of(holder);
    names: dict[str, str] = {};
    for st in steps {
        names[jid(st)] = st.name;
    }
    colours: dict[str, str] = {};
    for st in steps {
        colours[jid(st)] = LABEL_COLORS.get(st.color, "6A726E");
    }
    made = 0;
    seen: list[str] = [];
    for st in steps {
        for tr in st.transitions {
            named = tr.get("github_label", "");
            if not named or named.lower() in seen {
                continue;
            }
            seen.append(named.lower());
            result = gh_request(
                str(access[1]),
                "POST",
                "/repos/" + full_name + "/labels",
                {},
                {
                    "name": named,
                    "color": colours.get(tr["to"], "6A726E"),
                    "description": ("Flowline: " + st.name + " → " + names.get(tr["to"], ""))[:100],
                },
            );
            if result["ok"] {
                made = made + 1;
            } elif result.get("status") != 422 {
                write_failed(access[0], result, "label setup skipped for " + named);
            }
        }
    }
    return made;
}
