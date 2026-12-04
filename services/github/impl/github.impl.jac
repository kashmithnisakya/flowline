impl connection_of(holder: Root) -> any {
    found = [holder --> [?:GithubConnection]];
    return found[0] if found else None;
}

impl connection_view(c: any) -> GithubConnectionView {
    gaps = missing_config();
    configured = not gaps;
    if not isinstance(c, GithubConnection) or c.installation_id == 0 {
        return GithubConnectionView(connected=False, configured=configured, missing_config=gaps);
    }
    return GithubConnectionView(
        connected=True,
        account_login=c.account_login,
        account_avatar=c.account_avatar,
        status=c.status,
        connected_at=c.connected_at,
        last_sync_at=c.last_sync_at,
        webhook_seen_at=installation_seen_at(c.installation_id),
        configured=configured,
        missing_config=gaps,
    );
}

impl ensure_bound(holder: Root, c: any) {
    if not isinstance(c, GithubConnection) or c.installation_id == 0 or c.status == "invalid" {
        return;
    }
    if not root_for_installation(c.installation_id) {
        bind_installation(c.installation_id, jid(holder));
    }
}

impl token_of(c: any) -> str {
    if not isinstance(c, GithubConnection) or c.installation_id == 0 {
        return "";
    }
    return installation_token(c.installation_id);
}

impl mark_invalid(c: any, result: dict[str, any]) {
    if not isinstance(c, GithubConnection) {
        return;
    }
    if result.get("error") == "unauthorized" or result.get("error") == "not_found" {
        c.status = "invalid";
    }
}

impl not_connected -> dict[str, any] {
    return {"ok": False, "error": "not_connected", "message": "Connect the GitHub App first."};
}

impl read_connection(holder: Root) -> GithubConnectionView {
    c = connection_of(holder);
    ensure_bound(holder, c);
    return connection_view(c);
}

impl GithubStatus.look with Root entry {
    report read_connection(here);
}

impl StartGithubInstall.begin with Root entry {
    gaps = missing_config();
    if gaps {
        report {
            "ok": False,
            "error": "not_configured",
            "message": "The server is missing " + ", ".join(gaps) + ".",
            "missing": gaps,
        };
        disengage;
    }
    existing = [here --> [?:GithubConnection]];
    target = existing[0] if existing else None;
    if not target {
        target = here ++> GithubConnection();
        on_attached(here, target);
    }
    nonce = new_state();
    target.pending_state = nonce;
    target.pending_at = now_iso();
    report {"ok": True, "url": install_url(nonce)};
}

impl CompleteGithubInstall.finish with Root entry {
    existing = [here --> [?:GithubConnection]];
    target = existing[0] if existing else None;
    if not isinstance(target, GithubConnection) {
        report {
            "ok": False,
            "error": "no_pending_install",
            "message": "Start the install from this page first.",
        };
        disengage;
    }
    expected = target.pending_state;
    stamp = target.pending_at;
    target.pending_state = "";
    target.pending_at = "";
    if not expected or self.state != expected {
        report {
            "ok": False,
            "error": "bad_state",
            "message": "That install link did not come from this workspace.",
        };
        disengage;
    }
    if minutes_since(stamp) > INSTALL_WINDOW_MINUTES {
        report {
            "ok": False,
            "error": "expired",
            "message": "That install link expired. Try connecting again.",
        };
        disengage;
    }
    if self.installation_id <= 0 {
        report {
            "ok": False,
            "error": "invalid",
            "message": "GitHub did not send an installation id.",
        };
        disengage;
    }
    user_token = exchange_code(self.code);
    if not user_token {
        report {
            "ok": False,
            "error": "exchange_failed",
            "message": "GitHub would not confirm who authorized the install.",
        };
        disengage;
    }
    record = user_owns_installation(user_token, self.installation_id);
    if not record {
        report {
            "ok": False,
            "error": "not_yours",
            "message": "That installation is not one your GitHub account can see.",
        };
        disengage;
    }
    account = record.get("account") or {};
    login = "";
    avatar = "";
    if isinstance(account, dict) {
        login = str(account.get("login") or "");
        avatar = str(account.get("avatar_url") or "");
    }
    if target.installation_id and target.installation_id != self.installation_id {
        unbind_installation(target.installation_id);
    }
    target.installation_id = self.installation_id;
    target.account_login = login;
    target.account_avatar = avatar;
    target.status = "ok";
    target.connected_at = now_iso();
    bind_installation(self.installation_id, jid(here));
    report {"ok": True, "connection": encode(connection_view(target))};
}

impl DisconnectGithub.disconnect with Root entry {
    existing = [here --> [?:GithubConnection]];
    for c in existing {
        forget_installation(c.installation_id);
        unbind_installation(c.installation_id);
        del c;
    }
    report {"ok": True, "disconnected": True};
}

impl ListGithubRepos.browse with Root entry {
    c = connection_of(here);
    token = token_of(c);
    if not token {
        report not_connected();
        disengage;
    }
    page = self.page if self.page > 0 else 1;
    result = gh_request(
        token, "GET", "/installation/repositories", {"per_page": 100, "page": page}
    );
    if not result["ok"] {
        mark_invalid(c, result);
        report result;
        disengage;
    }
    data = result["data"];
    raw: list[any] = [];
    total = 0;
    if isinstance(data, dict) {
        got = data.get("repositories") or [];
        if isinstance(got, list) {
            raw = got;
        }
        total = int(data.get("total_count") or 0);
    }
    known: list[str] = [];
    for r in [here --> [?:Repo]] {
        known.append(r.full_name);
    }
    needle = self.query.strip().lower();
    rows: list[GhRepoRow] = [];
    for item in raw {
        if not isinstance(item, dict) {
            continue;
        }
        full = str(item.get("full_name") or "");
        if not full {
            continue;
        }
        if needle and needle not in full.lower() {
            continue;
        }
        rows.append(
            GhRepoRow(
                full_name=full,
                private=bool(item.get("private")),
                description=str(item.get("description") or ""),
                attached=full in known,
            ),
        );
    }
    rows.sort(key=lambda (r: GhRepoRow) { r.full_name });
    report {
        "ok": True,
        "rows": [repo_row_json(r) for r in rows],
        "page": page,
        "has_more": total > page * 100,
    };
}

impl owned_full_name(holder: Root, repo_id: str) -> str {
    target = resolve(repo_id);
    if not isinstance(target, Repo) or not owned(holder, target) {
        return "";
    }
    if not valid_full_name(target.full_name) {
        return "";
    }
    return target.full_name;
}

impl assignee_logins(item: dict[str, any]) -> list[str] {
    logins: list[str] = [];
    raw = item.get("assignees") or [];
    if isinstance(raw, list) {
        for a in raw {
            if isinstance(a, dict) {
                login = str(a.get("login") or "").lower();
                if login {
                    logins.append(login);
                }
            }
        }
    }
    return logins;
}

impl label_names(item: dict[str, any]) -> list[str] {
    labels: list[str] = [];
    raw_labels = item.get("labels") or [];
    if isinstance(raw_labels, list) {
        for l in raw_labels {
            if isinstance(l, dict) {
                labels.append(str(l.get("name") or ""));
            }
        }
    }
    return labels;
}

impl linked_issues(holder: Root, full_name: str, items: list[any]) -> dict[int, str] {
    numbers: list[int] = [];
    for item in items {
        if isinstance(item, dict) {
            number = int(item.get("number") or 0);
            if number > 0 {
                numbers.append(number);
            }
        }
    }
    found: dict[int, str] = {};
    for t in tasks_by_issue(holder, full_name, numbers) {
        found[t.gh_issue_number] = jid(t);
    }
    return found;
}

impl linked_pulls(holder: Root, full_name: str, items: list[any]) -> dict[int, str] {
    numbers: list[int] = [];
    links: list[str] = [];
    for item in items {
        if isinstance(item, dict) {
            number = int(item.get("number") or 0);
            if number > 0 {
                numbers.append(number);
            }
            url = str(item.get("html_url") or "");
            if url {
                links.append(url);
            }
        }
    }
    found: dict[int, str] = {};
    for t in tasks_by_pr_link(holder, links, numbers) {
        found[pr_number_from(t.pr_link)] = jid(t);
    }
    for t in tasks_by_pr(holder, full_name, numbers) {
        found[t.pr_number] = jid(t);
    }
    return found;
}

impl issue_row(item: dict[str, any], linked: dict[int, str], full_name: str) -> GhIssueRow {
    number = int(item.get("number") or 0);
    labels = label_names(item);
    assignee = "";
    who = item.get("assignee") or {};
    if isinstance(who, dict) {
        assignee = str(who.get("login") or "");
    }
    return GhIssueRow(
        number=number,
        title=str(item.get("title") or ""),
        state=str(item.get("state") or ""),
        labels=labels,
        assignee=assignee,
        html_url=str(item.get("html_url") or ""),
        already_imported=number in linked,
        imported_task_id=linked[number] if number in linked else "",
    );
}

impl pr_number_from(link: str) -> int {
    marker = "/pull/";
    if marker not in link {
        return 0;
    }
    tail = link.split(marker)[-1];
    digits = "";
    for ch in tail {
        if not ch.isdigit() {
            break;
        }
        digits = digits + ch;
    }
    if not digits {
        return 0;
    }
    return int(digits);
}

impl repo_from_link(link: str) -> str {
    base = "https://github.com/";
    if not link.startswith(base) {
        return "";
    }
    parts = link[len(base):].split("/");
    if len(parts) < 2 or not parts[0] or not parts[1] {
        return "";
    }
    return parts[0] + "/" + parts[1];
}

impl repo_from_api_url(url: str) -> str {
    marker = "/repos/";
    if marker not in url {
        return "";
    }
    parts = [p for p in url.split(marker)[-1].split("/") if p];
    if len(parts) < 2 {
        return "";
    }
    return parts[0] + "/" + parts[1];
}

impl pr_state_of(item: dict[str, any]) -> str {
    merged = item.get("merged_at");
    pr = item.get("pull_request");
    if not merged and isinstance(pr, dict) {
        merged = pr.get("merged_at");
    }
    if merged {
        return "merged";
    }
    state = str(item.get("state") or "");
    if state == "open" and bool(item.get("draft")) {
        return "draft";
    }
    return state;
}

impl fetch_repo_page(
    token: str, full_name: str, kind: str, state: str, page: int
) -> dict[str, any] {
    return gh_request(
        token,
        "GET",
        "/repos/" + full_name + "/" + kind,
        {"state": state, "per_page": PAGE_SIZE, "page": page},
    );
}

impl trim_issue(item: dict[str, any]) -> dict[str, any] {
    who = item.get("assignee") or {};
    login = str(who.get("login") or "") if isinstance(who, dict) else "";
    return {
        "number": int(item.get("number") or 0),
        "title": str(item.get("title") or ""),
        "state": str(item.get("state") or ""),
        "labels": [{"name": n} for n in label_names(item)],
        "assignee": {"login": login},
        "html_url": str(item.get("html_url") or ""),
    };
}

impl trim_pull(item: dict[str, any]) -> dict[str, any] {
    who = item.get("user") or {};
    login = str(who.get("login") or "") if isinstance(who, dict) else "";
    return {
        "number": int(item.get("number") or 0),
        "title": str(item.get("title") or ""),
        "state": str(item.get("state") or ""),
        "draft": bool(item.get("draft")),
        "merged_at": str(item.get("merged_at") or ""),
        "user": {"login": login},
        "html_url": str(item.get("html_url") or ""),
        "updated_at": str(item.get("updated_at") or ""),
    };
}

impl issue_rows(holder: Root, full_name: str, raw: list[any]) -> list[GhIssueRow] {
    items: list[any] = [];
    for item in raw {
        if isinstance(item, dict) and not item.get("pull_request") {
            items.append(item);
        }
    }
    linked = linked_issues(holder, full_name, items);
    rows: list[GhIssueRow] = [];
    for item in items {
        rows.append(issue_row(item, linked, full_name));
    }
    return rows;
}

impl pull_rows(holder: Root, full_name: str, raw: list[any]) -> list[GhPrRow] {
    items: list[any] = [];
    for item in raw {
        if isinstance(item, dict) {
            items.append(item);
        }
    }
    linked = linked_pulls(holder, full_name, items);
    rows: list[GhPrRow] = [];
    for item in items {
        number = int(item.get("number") or 0);
        author = "";
        who = item.get("user") or {};
        if isinstance(who, dict) {
            author = str(who.get("login") or "");
        }
        rows.append(
            GhPrRow(
                number=number,
                title=str(item.get("title") or ""),
                state=pr_state_of(item),
                author=author,
                html_url=str(item.get("html_url") or ""),
                linked_task_id=linked[number] if number in linked else "",
                updated_at=str(item.get("updated_at") or ""),
            ),
        );
    }
    return rows;
}

impl keep_repo_list(repo_id: str, kind: str, state: str, raw: list[any], stamp: str) {
    items: list[dict[str, any]] = [];
    for item in raw[:PAGE_SIZE] {
        if not isinstance(item, dict) {
            continue;
        }
        if kind == "issues" {
            if item.get("pull_request") {
                continue;
            }
            items.append(trim_issue(item));
        } else {
            items.append(trim_pull(item));
        }
    }
    store_repo_list(repo_id, kind, state, items, len(raw) >= PAGE_SIZE, stamp);
}

impl stored_page(
    holder: Root, repo_id: str, full_name: str, kind: str, state: str
) -> dict[str, any] {
    stored = read_repo_list(repo_id, kind, state);
    items: list[any] = stored.get("items") or [];
    synced = str(stored.get("synced_at") or "");
    rows: any = (
        [issue_row_json(r) for r in issue_rows(holder, full_name, items)]
            if kind == "issues"
            else [pull_row_json(r) for r in pull_rows(holder, full_name, items)]
    );
    return {
        "ok": True,
        "rows": rows,
        "page": 1,
        "has_more": bool(stored.get("has_more")),
        "synced_at": synced,
        "stale": minutes_since(synced) >= LIST_CACHE_MINUTES,
    };
}

impl live_page(
    holder: Root, c: any, repo_id: str, full_name: str, kind: str, state: str, page: int
) -> dict[str, any] {
    token = token_of(c);
    if not token {
        return not_connected();
    }
    result = fetch_repo_page(token, full_name, kind, state, page);
    if not result["ok"] {
        mark_invalid(c, result);
        return result;
    }
    data = result["data"];
    raw: list[any] = [];
    if isinstance(data, list) {
        raw = data;
    }
    stamp = now_iso();
    if page == 1 {
        keep_repo_list(repo_id, kind, state, raw, stamp);
    }
    rows: any = (
        [issue_row_json(r) for r in issue_rows(holder, full_name, raw)]
            if kind == "issues"
            else [pull_row_json(r) for r in pull_rows(holder, full_name, raw)]
    );
    return {
        "ok": True,
        "rows": rows,
        "page": page,
        "has_more": len(raw) >= PAGE_SIZE,
        "synced_at": stamp,
        "stale": False,
    };
}

impl empty_page(page: int) -> dict[str, any] {
    return {
        "ok": True,
        "rows": [],
        "page": page,
        "has_more": False,
        "synced_at": "",
        "stale": False,
    };
}

impl ListRepoIssues.browse with Root entry {
    full_name = owned_full_name(here, self.repo_id);
    if not full_name {
        report empty_page(self.page);
        disengage;
    }
    want = self.state if self.state in ["open", "closed", "all"] else "open";
    page = self.page if self.page > 0 else 1;
    if page == 1 and not self.refresh {
        report stored_page(here, self.repo_id, full_name, "issues", want);
        disengage;
    }
    report live_page(here, connection_of(here), self.repo_id, full_name, "issues", want, page);
}

impl ListRepoPulls.browse with Root entry {
    full_name = owned_full_name(here, self.repo_id);
    if not full_name {
        report empty_page(self.page);
        disengage;
    }
    want = self.state if self.state in ["open", "closed", "all"] else "open";
    page = self.page if self.page > 0 else 1;
    if page == 1 and not self.refresh {
        report stored_page(here, self.repo_id, full_name, "pulls", want);
        disengage;
    }
    report live_page(here, connection_of(here), self.repo_id, full_name, "pulls", want, page);
}

impl SearchRepoItems.search with Root entry {
    full_name = owned_full_name(here, self.repo_id);
    if not full_name {
        report {"ok": True, "rows": [], "page": self.page, "has_more": False};
        disengage;
    }
    terms = self.query.strip();
    if not terms {
        report {"ok": True, "rows": [], "page": self.page, "has_more": False};
        disengage;
    }
    c = connection_of(here);
    token = token_of(c);
    if not token {
        report not_connected();
        disengage;
    }
    pulls = self.kind == "pulls";
    q: str = "repo:" + full_name + (" is:pr" if pulls else " is:issue");
    want = self.state if self.state in ["open", "closed", "all"] else "open";
    if want != "all" {
        q = q + " state:" + want;
    }
    q = q + " " + terms;
    page = self.page if self.page > 0 else 1;
    result = gh_request(
        token, "GET", "/search/issues", {"q": q, "per_page": PAGE_SIZE, "page": page}
    );
    if not result["ok"] {
        mark_invalid(c, result);
        report result;
        disengage;
    }
    data = result["data"];
    items: list[any] = [];
    total = 0;
    if isinstance(data, dict) {
        got = data.get("items") or [];
        if isinstance(got, list) {
            items = got;
        }
        total = int(data.get("total_count") or 0);
    }
    linked = (
        linked_pulls(here, full_name, items) if pulls else linked_issues(here, full_name, items)
    );
    issue_rows: list[GhIssueRow] = [];
    pr_rows: list[GhPrRow] = [];
    for item in items {
        if not isinstance(item, dict) {
            continue;
        }
        if pulls {
            number = int(item.get("number") or 0);
            url = str(item.get("html_url") or "");
            author = "";
            who = item.get("user") or {};
            if isinstance(who, dict) {
                author = str(who.get("login") or "");
            }
            flat: dict[str, any] = {"state": item.get("state"), "draft": item.get("draft")};
            pr_meta = item.get("pull_request") or {};
            if isinstance(pr_meta, dict) {
                flat["merged_at"] = pr_meta.get("merged_at");
            }
            pr_rows.append(
                GhPrRow(
                    number=number,
                    title=str(item.get("title") or ""),
                    state=pr_state_of(flat),
                    author=author,
                    html_url=url,
                    linked_task_id=linked[number] if number in linked else "",
                    updated_at=str(item.get("updated_at") or ""),
                ),
            );
        } else {
            if item.get("pull_request") {
                continue;
            }
            issue_rows.append(issue_row(item, linked, full_name));
        }
    }
    report {
        "ok": True,
        "rows": [pull_row_json(r) for r in pr_rows]
            if pulls
            else [issue_row_json(r) for r in issue_rows],
        "page": page,
        "has_more": total > page * PAGE_SIZE,
    };
}

impl first_done_step(holder: Root) -> str {
    done_step = "";
    done_sort = 0.0;
    for s in steps_of(holder) {
        if s.kind != "done" {
            continue;
        }
        if not done_step or s.sort_order < done_sort {
            done_step = jid(s);
            done_sort = s.sort_order;
        }
    }
    return done_step;
}

impl auto_done_land(
    holder: Root, t: Task, step_id: str, step_name: str, why: str, stamp: str, peak: float
) -> float {
    if peak < 0.0 {
        peak = status_peak(holder, "Done");
    }
    peak = peak + 1024.0;
    from_step = t.step_id;
    t.set_status("Done", stamp);
    t.step_id = step_id;
    t.sort_order = peak;
    t.updated_at = stamp;
    labelled = sync_step_labels(holder, t, from_step, step_id, "");
    record_task_event(
        holder,
        t,
        "Moved to " + step_name + " · " + why + (" · " + labelled if labelled else ""),
        stamp,
    );
    return peak;
}

impl entry_landing(holder: Root) -> list[str] {
    entry_step = "";
    entry_sort = 0.0;
    for s in steps_of(holder) {
        if s.kind != "start" {
            continue;
        }
        if not entry_step or s.sort_order < entry_sort {
            entry_step = jid(s);
            entry_sort = s.sort_order;
        }
    }
    if entry_step {
        mapped = status_for_step(holder, entry_step);
        if mapped {
            return [mapped, entry_step];
        }
    }
    return ["Backlog", ""];
}

impl file_issue_item(
    holder: Root,
    item: dict[str, any],
    full_name: str,
    number: int,
    target_project: Project,
    members: list[Member],
    col: str,
    step: str,
    done_step: str,
    peaks: dict[str, float],
) -> Task {
    issue_state = str(item.get("state") or "open");
    landing = "Done" if issue_state == "closed" else col;
    landing_step = done_step if issue_state == "closed" else step;
    if landing not in peaks {
        peaks[landing] = status_peak(holder, landing);
    }
    peaks[landing] = peaks[landing] + 1024.0;
    subs = item.get("sub_issues_summary") or {};
    sub_total = int(subs.get("total") or 0) if isinstance(subs, dict) else 0;
    sub_done = int(subs.get("completed") or 0) if isinstance(subs, dict) else 0;
    body = str(item.get("body") or "");
    stamp = now_iso();
    made = str(item.get("created_at") or "") or stamp;
    closed = str(item.get("closed_at") or "") or stamp;
    fresh = target_project ++> Task(
        title=str(item.get("title") or ("Issue #" + str(number))),
        category="",
        tags=clean_tags(label_names(item)),
        gh_labels=label_names(item),
        priority="Medium",
        status=landing,
        step_id=landing_step,
        notes=body[:2000],
        issue_link=str(item.get("html_url") or ""),
        created_at=made,
        updated_at=stamp,
        done_at=closed if landing == "Done" else "",
        sort_order=peaks[landing],
        gh_repo=full_name,
        gh_issue_number=number,
        gh_issue_state=issue_state,
        gh_synced_at=stamp,
        gh_updated_at=str(item.get("updated_at") or ""),
        gh_sub_total=sub_total,
        gh_sub_done=sub_done,
        project_id=jid(target_project),
    );
    on_attached(holder, fresh);
    fresh.keep_keys();
    count_task(target_project, fresh, 1);
    logins = assignee_logins(item);
    fresh.gh_assignees = logins;
    linked: list[str] = [];
    for m in members {
        if m.github_username and m.github_username.lower() in logins {
            fresh +>:AssignedTo():+> m;
            linked.append(jid(m));
        }
    }
    fresh.assignee_ids = linked;
    return fresh;
}

impl ImportIssues.pull with Root entry {
    full_name = owned_full_name(here, self.repo_id);
    if not full_name {
        report {"ok": False, "error": "not_found", "message": "Unknown repo."};
        disengage;
    }
    c = connection_of(here);
    token = token_of(c);
    if not token {
        report not_connected();
        disengage;
    }
    col = self.status if self.status in STATUSES else "Backlog";
    step = "";
    if self.step_id {
        mapped = status_for_step(here, self.step_id);
        if mapped {
            col = mapped;
            step = self.step_id;
        }
    }
    done_step = first_done_step(here);
    repo_node = resolve(self.repo_id);
    homes: list[Project] = [];
    proj = resolve(self.project_id);
    if isinstance(proj, Project) and owned(here, proj) {
        homes = [proj];
    } elif isinstance(repo_node, Repo) {
        linked_repo: Repo = repo_node;
        homes = [linked_repo <-:HasRepo:<- [?:Project]];
    }
    if not homes {
        report {
            "ok": False,
            "error": "project_required",
            "message": "Attach this repo to a project first.",
        };
        disengage;
    }
    members = members_of(here);
    wanted = self.numbers[:IMPORT_CAP];
    held: dict[int, bool] = {};
    for t in tasks_by_issue(here, full_name, wanted) {
        held[t.gh_issue_number] = True;
    }
    imported: list[TaskView] = [];
    filed: list[Task] = [];
    skipped: list[int] = [];
    failed: list[int] = [];
    peaks: dict[str, float] = {};
    step_peaks: dict[str, float] = {};
    for number in wanted {
        if number <= 0 {
            continue;
        }
        if number in held {
            skipped.append(number);
            continue;
        }
        result = gh_request(token, "GET", "/repos/" + full_name + "/issues/" + str(number));
        if not result["ok"] {
            mark_invalid(c, result);
            failed.append(number);
            continue;
        }
        item = result["data"];
        if not isinstance(item, dict) {
            failed.append(number);
            continue;
        }
        if item.get("pull_request") {
            failed.append(number);
            continue;
        }
        fresh = file_issue_item(
            here, item, full_name, number, homes[0], members, col, step, done_step, peaks
        );
        if fresh.gh_labels {
            follow_trigger(
                here,
                fresh,
                "label",
                fresh.gh_labels,
                "labelled " + ", ".join(fresh.gh_labels),
                now_iso(),
                step_peaks,
            );
        }
        filed.append(fresh);
        imported.append(fresh.to_view());
    }
    log_imports(here, filed, now_iso());
    report {"ok": True, "imported": imported, "skipped": skipped, "failed": failed};
}

impl CreateIssueFromTask.push with Task entry {
    holder = root;
    if here.gh_issue_number != 0 {
        report {
            "ok": False,
            "error": "already_linked",
            "message": "This task already has a GitHub issue.",
        };
        disengage;
    }
    full_name = owned_full_name(holder, self.repo_id);
    if not full_name {
        report {"ok": False, "error": "not_found", "message": "Unknown repo."};
        disengage;
    }
    c = connection_of(holder);
    token = token_of(c);
    if not token {
        report not_connected();
        disengage;
    }
    body = here.notes;
    if body {
        body = body + "\n\n---\nTracked in Flowline.";
    } else {
        body = "Tracked in Flowline.";
    }
    result = gh_request(
        token, "POST", "/repos/" + full_name + "/issues", {}, {"title": here.title, "body": body}
    );
    if not result["ok"] {
        mark_invalid(c, result);
        report result;
        disengage;
    }
    item = result["data"];
    if not isinstance(item, dict) {
        report {"ok": False, "error": "invalid", "message": "GitHub did not return the new issue."};
        disengage;
    }
    stamp = now_iso();
    here.gh_repo = full_name;
    here.gh_issue_number = int(item.get("number") or 0);
    here.gh_issue_state = str(item.get("state") or "open");
    here.gh_synced_at = stamp;
    here.issue_link = str(item.get("html_url") or "");
    here.updated_at = stamp;
    record_task_event(
        holder, here, "Opened GitHub issue " + full_name + " #" + str(here.gh_issue_number), stamp
    );
    report {"ok": True, "task": encode(here.to_view())};
    disengage;
}

impl SetRepoAutoSync.put with Root entry {
    target = resolve(self.repo_id);
    if not isinstance(target, Repo) or not owned(here, target) {
        report {"ok": False, "error": "not_found", "message": "Unknown repo."};
        disengage;
    }
    target.auto_sync = self.enabled;
    if self.enabled {
        target.issue_cursor = "";
    }
    report {"ok": True, "repo": encode(repo_view(target))};
}

impl SetRepoAutoDone.put with Root entry {
    target = resolve(self.repo_id);
    if not isinstance(target, Repo) or not owned(here, target) {
        report {"ok": False, "error": "not_found", "message": "Unknown repo."};
        disengage;
    }
    target.auto_done = self.enabled;
    report {"ok": True, "repo": encode(repo_view(target))};
}

impl SetRepoLabelSync.put with Root entry {
    target = resolve(self.repo_id);
    if not isinstance(target, Repo) or not owned(here, target) {
        report {"ok": False, "error": "not_found", "message": "Unknown repo."};
        disengage;
    }
    target.label_sync = self.enabled;
    made = ensure_repo_labels(here, target.full_name) if self.enabled else 0;
    report {"ok": True, "repo": encode(repo_view(target)), "labels": made};
}

impl SetRepoAutoClose.put with Root entry {
    target = resolve(self.repo_id);
    if not isinstance(target, Repo) or not owned(here, target) {
        report {"ok": False, "error": "not_found", "message": "Unknown repo."};
        disengage;
    }
    target.auto_close = self.enabled;
    report {"ok": True, "repo": encode(repo_view(target))};
}

impl sync_context(holder: Root, c: any, token: str, stamp: str) -> SyncContext {
    ctx = SyncContext(holder=holder, connection=c, token=token, stamp=stamp, started=clock());
    for r in [holder --> [?:Repo]] {
        if not valid_full_name(r.full_name) {
            continue;
        }
        ctx.tracked.append(r.full_name);
        ctx.by_name[r.full_name] = r;
        if r.auto_done {
            ctx.merge_done.append(r.full_name);
        }
    }
    for t in unnumbered_pr_links(holder) {
        guess_repo = repo_from_link(t.pr_link);
        guess_number = pr_number_from(t.pr_link);
        if guess_number > 0 and guess_repo in ctx.tracked {
            t.pr_number = guess_number;
            if not t.gh_repo {
                t.gh_repo = guess_repo;
            }
            key = t.gh_repo + "#" + str(guess_number);
            ctx.task_by_pr[key] = t;
            ctx.looked_pr[key] = True;
            ctx.linked = ctx.linked + 1;
        }
    }
    ctx.landing = entry_landing(holder);
    ctx.done_step = first_done_step(holder);
    if ctx.done_step {
        st = resolve(ctx.done_step);
        if isinstance(st, WorkflowStep) {
            ctx.done_name = st.name;
        }
    }
    ctx.members = members_of(holder);
    return ctx;
}

impl prefetch_issues(ctx: SyncContext, full_name: str, numbers: list[int]) {
    wanted = [n for n in numbers if full_name + "#" + str(n) not in ctx.looked_key];
    for t in tasks_by_issue(ctx.holder, full_name, wanted) {
        ctx.task_by_key[full_name + "#" + str(t.gh_issue_number)] = t;
        ctx.linked = ctx.linked + 1;
    }
    for n in wanted {
        ctx.looked_key[full_name + "#" + str(n)] = True;
    }
}

impl prefetch_pulls(ctx: SyncContext, full_name: str, numbers: list[int]) {
    wanted = [n for n in numbers if full_name + "#" + str(n) not in ctx.looked_pr];
    for t in tasks_by_pr(ctx.holder, full_name, wanted) {
        ctx.task_by_pr[full_name + "#" + str(t.pr_number)] = t;
        ctx.linked = ctx.linked + 1;
    }
    for n in wanted {
        ctx.looked_pr[full_name + "#" + str(n)] = True;
    }
}

impl issue_task(ctx: SyncContext, full_name: str, number: int) -> list[Task] {
    key = full_name + "#" + str(number);
    if key not in ctx.looked_key {
        prefetch_issues(ctx, full_name, [number]);
    }
    return [ctx.task_by_key[key]] if key in ctx.task_by_key else [];
}

impl pull_task(ctx: SyncContext, full_name: str, number: int) -> list[Task] {
    key = full_name + "#" + str(number);
    if key not in ctx.looked_pr {
        prefetch_pulls(ctx, full_name, [number]);
    }
    return [ctx.task_by_pr[key]] if key in ctx.task_by_pr else [];
}

impl remember_issue(ctx: SyncContext, key: str, t: Task) {
    ctx.task_by_key[key] = t;
    ctx.looked_key[key] = True;
}

impl reseed(t: Task, was_seeded: bool, before: list[str]) {
    now_seeded = seeded_done(t);
    for p in task_project(t) {
        if was_seeded != now_seeded {
            p.seeded_done_total = p.seeded_done_total + (1 if now_seeded else -1);
        }
        shift_history(p, before, history_days(t));
    }
}

impl stamp_updated(t: Task, item: dict[str, any]) {
    updated = str(item.get("updated_at") or "");
    if updated > t.gh_updated_at {
        t.gh_updated_at = updated;
    }
}

impl stamp_pr_updated(t: Task, item: dict[str, any]) {
    updated = str(item.get("updated_at") or "");
    if updated > t.pr_updated_at {
        t.pr_updated_at = updated;
    }
}

impl closed_refs(full_name: str, body: str) -> list[int] {
    found: list[int] = [];
    for hit in re.finditer(CLOSING_REF, body, re.IGNORECASE) {
        named = hit.group(1) or full_name;
        number = int(hit.group(2));
        if named.lower() == full_name.lower() and number not in found {
            found.append(number);
        }
    }
    return found;
}

impl pr_task(ctx: SyncContext, full_name: str, item: dict[str, any]) -> list[Task] {
    number = int(item.get("number") or 0);
    if number <= 0 {
        return [];
    }
    hits = pull_task(ctx, full_name, number);
    if hits {
        return hits;
    }
    for ref in closed_refs(full_name, str(item.get("body") or "")) {
        for t in issue_task(ctx, full_name, ref) {
            if t.pr_number or t.pr_link {
                continue;
            }
            t.pr_number = number;
            t.pr_link = str(item.get("html_url") or "");
            key = full_name + "#" + str(number);
            ctx.task_by_pr[key] = t;
            ctx.looked_pr[key] = True;
            ctx.linked = ctx.linked + 1;
            record_task_event(
                ctx.holder, t, "Linked PR " + full_name + " #" + str(number), event_time(item)
            );
            return [t];
        }
    }
    return [];
}

impl added_labels(held: list[str], now: list[str]) -> list[str] {
    return [name for name in now if name not in held];
}

impl apply_pr_item(ctx: SyncContext, full_name: str, key: str, item: dict[str, any]) {
    hits = pr_task(ctx, full_name, item);
    if not hits {
        return;
    }
    pt = hits[0];
    labels = label_names(item);
    fresh_labels = added_labels(pt.pr_labels, labels);
    pt.pr_labels = labels;
    if fresh_labels {
        follow_trigger(
            ctx.holder,
            pt,
            "label",
            fresh_labels,
            "labelled " + ", ".join(fresh_labels),
            event_time(item),
            ctx.step_peaks,
        );
    }
    fresh_pr = pr_state_of(item);
    if fresh_pr and fresh_pr != pt.pr_state {
        pt.pr_state = fresh_pr;
        ctx.refreshed = ctx.refreshed + 1;
        followed = fresh_pr == "merged"
            and follow_trigger(
                ctx.holder, pt, "pr_merged", [], "PR merged", event_time(item), ctx.step_peaks
            );
        if followed {
            ctx.auto_done_moves = ctx.auto_done_moves + 1;
        }
        if fresh_pr == "merged"
            and not followed
            and full_name in ctx.merge_done
            and pt.status in MERGE_SUGGEST_STATUSES
        {
            ctx.done_peak = auto_done_land(
                ctx.holder,
                pt,
                ctx.done_step,
                ctx.done_name,
                "PR merged",
                event_time(item),
                ctx.done_peak,
            );
            ctx.auto_done_moves = ctx.auto_done_moves + 1;
        }
    }
    pt.gh_synced_at = ctx.stamp;
    stamp_pr_updated(pt, item);
}

impl apply_issue_item(
    ctx: SyncContext, r: Repo, repo_project: any, key: str, number: int, item: dict[str, any]
) -> bool {
    full_name = r.full_name;
    hits = issue_task(ctx, full_name, number);
    if not hits {
        if r.auto_sync and not isinstance(repo_project, Project) {
            ctx.unfiled = ctx.unfiled + 1;
        } elif r.auto_sync {
            fresh = file_issue_item(
                ctx.holder,
                item,
                full_name,
                number,
                repo_project,
                ctx.members,
                ctx.landing[0],
                ctx.landing[1],
                ctx.done_step,
                ctx.peaks,
            );
            remember_issue(ctx, key, fresh);
            ctx.filed.append(fresh);
            ctx.auto_added = ctx.auto_added + 1;
            if fresh.gh_labels {
                follow_trigger(
                    ctx.holder,
                    fresh,
                    "label",
                    fresh.gh_labels,
                    "labelled " + ", ".join(fresh.gh_labels),
                    event_time(item),
                    ctx.step_peaks,
                );
            }
        }
        return False;
    }
    t = hits[0];
    was_seeded = seeded_done(t);
    before = history_days(t);
    made = str(item.get("created_at") or "");
    if made and made < t.created_at {
        t.created_at = made;
    }
    closed = str(item.get("closed_at") or "");
    if closed and t.status == "Done" and (not t.done_at or closed < t.done_at) {
        t.done_at = closed;
    }
    reseed(t, was_seeded, before);
    fresh_state = str(item.get("state") or "");
    if fresh_state and fresh_state != t.gh_issue_state {
        t.gh_issue_state = fresh_state;
        ctx.refreshed = ctx.refreshed + 1;
        if fresh_state == "closed" and full_name in ctx.merge_done and t.status != "Done" {
            ctx.done_peak = auto_done_land(
                ctx.holder,
                t,
                ctx.done_step,
                ctx.done_name,
                "issue closed",
                event_time(item),
                ctx.done_peak,
            );
            ctx.auto_done_moves = ctx.auto_done_moves + 1;
        }
    }
    logins = assignee_logins(item);
    if logins != t.gh_assignees {
        t.gh_assignees = logins;
        ctx.refreshed = ctx.refreshed + 1;
    }
    labels = label_names(item);
    fresh_labels = added_labels(t.gh_labels, labels);
    t.gh_labels = labels;
    if fresh_labels and t.status != "Done" {
        follow_trigger(
            ctx.holder,
            t,
            "label",
            fresh_labels,
            "labelled " + ", ".join(fresh_labels),
            event_time(item),
            ctx.step_peaks,
        );
    }
    subs = item.get("sub_issues_summary") or {};
    pair = [t.gh_sub_total, t.gh_sub_done];
    if isinstance(subs, dict) {
        pair = [int(subs.get("total") or 0), int(subs.get("completed") or 0)];
    }
    moved = pair[0] != t.gh_sub_total or pair[1] != t.gh_sub_done;
    t.gh_sub_total = pair[0];
    t.gh_sub_done = pair[1];
    if moved and pair[0] == 0 {
        for kid_t in children_of(ctx.holder, full_name, number) {
            kid_t.gh_parent_repo = "";
            kid_t.gh_parent_number = 0;
        }
    }
    unstamped = False;
    if pair[0] > 0 and key not in ctx.child_stamped {
        if children_of(ctx.holder, full_name, number) {
            ctx.child_stamped[key] = True;
        } else {
            unstamped = True;
        }
    }
    t.gh_synced_at = ctx.stamp;
    stamp_updated(t, item);
    return (moved and pair[0] > 0) or unstamped;
}

impl refresh_family(ctx: SyncContext, full_name: str, key: str, number: int) {
    ctx.family_calls = ctx.family_calls + 1;
    kids = gh_request(
        ctx.token, "GET", "/repos/" + full_name + "/issues/" + str(number) + "/sub_issues"
    );
    if kids["ok"] and isinstance(kids["data"], list) {
        for kid in kids["data"] {
            if not isinstance(kid, dict) {
                continue;
            }
            child_repo = repo_from_api_url(str(kid.get("repository_url") or ""));
            for child in issue_task(ctx, child_repo, int(kid.get("number") or 0)) {
                child.gh_parent_repo = full_name;
                child.gh_parent_number = number;
                ctx.child_stamped[key] = True;
            }
        }
    } else {
        mark_invalid(ctx.connection, kids);
    }
}

impl delivery_outcome(kind: str, detail: str = "") -> dict[str, any] {
    return {"ok": True, "outcome": kind, "detail": detail};
}

impl event_time(item: dict[str, any]) -> str {
    stamp = str(
        item.get("merged_at")
            or item.get("closed_at")
            or item.get("submitted_at")
            or item.get("updated_at")
            or "",
    );
    return stamp or now_iso();
}

impl stale(item: dict[str, any], seen: str) -> bool {
    updated = str(item.get("updated_at") or "");
    return bool(updated) and bool(seen) and updated <= seen;
}

impl repo_of(repo: dict[str, any], item: dict[str, any]) -> str {
    named = str(repo.get("full_name") or "");
    return named or repo_from_api_url(str(item.get("repository_url") or ""));
}

impl repo_project_of(ctx: SyncContext, full_name: str) -> any {
    attached = [ctx.by_name[full_name] <-:HasRepo:<- [?:Project]];
    return attached[0] if attached else None;
}

impl apply_issue(
    ctx: SyncContext, full_name: str, action: str, item: dict[str, any]
) -> dict[str, any] {
    number = int(item.get("number") or 0);
    if number <= 0 {
        return delivery_outcome("ignored", "no issue number");
    }
    key = full_name + "#" + str(number);
    if item.get("pull_request") {
        return apply_pull(ctx, full_name, action, item);
    }
    hits = issue_task(ctx, full_name, number);
    if action == "deleted" or action == "transferred" {
        for t in hits {
            t.gh_issue_number = 0;
            t.gh_issue_state = "";
            t.gh_synced_at = ctx.stamp;
            return delivery_outcome("unlinked", key);
        }
        return delivery_outcome("ignored", key);
    }
    if hits and stale(item, hits[0].gh_updated_at) {
        return delivery_outcome("stale", key);
    }
    apply_issue_item(
        ctx, ctx.by_name[full_name], repo_project_of(ctx, full_name), key, number, item
    );
    return delivery_outcome("applied", key);
}

impl apply_pull(
    ctx: SyncContext, full_name: str, action: str, item: dict[str, any]
) -> dict[str, any] {
    number = int(item.get("number") or 0);
    key = full_name + "#" + str(number);
    hits = pr_task(ctx, full_name, item);
    if not hits {
        return delivery_outcome("unlinked", key);
    }
    if stale(item, hits[0].pr_updated_at) {
        return delivery_outcome("stale", key);
    }
    apply_pr_item(ctx, full_name, key, item);
    if action == "synchronize" {
        rereview(ctx, hits[0], key, item);
    }
    if action == "review_requested" {
        hits[0].pr_review_state = "requested";
    } elif action == "review_request_removed" {
        hits[0].pr_review_state = "";
    }
    return delivery_outcome("applied", key);
}

impl rereview(ctx: SyncContext, t: Task, key: str, item: dict[str, any]) {
    step = resolve(t.step_id) if t.step_id else None;
    if not isinstance(step, WorkflowStep) or not owned(ctx.holder, step) {
        return;
    }
    stamp = event_time(item);
    tail = queue_responsibilities(ctx.holder, t, step, stamp, True);
    if tail {
        record_task_event(ctx.holder, t, "New commits on PR " + key + tail, stamp);
    }
}

impl apply_review(
    ctx: SyncContext, full_name: str, review: dict[str, any], item: dict[str, any]
) -> dict[str, any] {
    number = int(item.get("number") or 0);
    key = full_name + "#" + str(number);
    hits = pull_task(ctx, full_name, number) if number > 0 else [];
    if not hits {
        return delivery_outcome("unlinked", key);
    }
    verdict = str(review.get("state") or "").lower();
    if verdict not in REVIEW_VERDICTS {
        return delivery_outcome("ignored", key + " " + (verdict or "no state"));
    }
    t = hits[0];
    at = str(review.get("submitted_at") or "");
    if at and t.pr_review_at and at <= t.pr_review_at {
        return delivery_outcome("stale", key);
    }
    was_verdict = t.pr_review_state;
    t.pr_review_state = verdict;
    if at > t.pr_review_at {
        t.pr_review_at = at;
    }
    if verdict == "changes_requested" and was_verdict != verdict {
        follow_trigger(
            ctx.holder,
            t,
            "changes_requested",
            [],
            "changes requested",
            at or ctx.stamp,
            ctx.step_peaks,
        );
    }
    t.gh_synced_at = ctx.stamp;
    ctx.refreshed = ctx.refreshed + 1;
    return delivery_outcome("applied", key);
}

impl apply_family(
    ctx: SyncContext,
    action: str,
    parent: dict[str, any],
    parent_repo: dict[str, any],
    child: dict[str, any],
    child_repo: dict[str, any],
) -> dict[str, any] {
    p_repo = repo_of(parent_repo, parent);
    c_repo = repo_of(child_repo, child);
    p_num = int(parent.get("number") or 0);
    c_num = int(child.get("number") or 0);
    if not p_repo or not c_repo or p_num <= 0 or c_num <= 0 {
        return delivery_outcome("ignored", "family payload incomplete");
    }
    if p_repo not in ctx.tracked and c_repo not in ctx.tracked {
        return delivery_outcome("untracked", p_repo + " / " + c_repo);
    }
    added = action.endswith("_added");
    touched = 0;
    child_key = c_repo + "#" + str(c_num);
    for kid in issue_task(ctx, c_repo, c_num) {
        if added {
            kid.gh_parent_repo = p_repo;
            kid.gh_parent_number = p_num;
        } elif kid.gh_parent_repo == p_repo and kid.gh_parent_number == p_num {
            kid.gh_parent_repo = "";
            kid.gh_parent_number = 0;
        }
        kid.gh_synced_at = ctx.stamp;
        touched = touched + 1;
    }
    parent_key = p_repo + "#" + str(p_num);
    for par in issue_task(ctx, p_repo, p_num) {
        subs = parent.get("sub_issues_summary") or {};
        if isinstance(subs, dict) and subs {
            par.gh_sub_total = int(subs.get("total") or 0);
            par.gh_sub_done = int(subs.get("completed") or 0);
        } elif added {
            par.gh_sub_total = par.gh_sub_total + 1;
        } elif par.gh_sub_total > 0 {
            par.gh_sub_total = par.gh_sub_total - 1;
        }
        par.gh_synced_at = ctx.stamp;
        touched = touched + 1;
    }
    if touched == 0 {
        return delivery_outcome("unlinked", parent_key + " > " + child_key);
    }
    return delivery_outcome("applied", parent_key + " > " + child_key);
}

impl apply_installation(ctx: SyncContext, action: str) -> dict[str, any] {
    c = ctx.connection;
    if not isinstance(c, GithubConnection) {
        return delivery_outcome("ignored", "installation." + action);
    }
    if action == "deleted" {
        c.status = "invalid";
        forget_installation(c.installation_id);
        unbind_installation(c.installation_id);
        return delivery_outcome("applied", "installation deleted");
    }
    if action == "suspend" {
        c.status = "invalid";
        return delivery_outcome("applied", "installation suspended");
    }
    if action == "unsuspend" {
        c.status = "ok";
        return delivery_outcome("applied", "installation unsuspended");
    }
    return delivery_outcome("ignored", "installation." + action);
}

impl apply_repo_access(
    ctx: SyncContext, action: str, removed: list[dict[str, any]]
) -> dict[str, any] {
    if action != "removed" {
        return delivery_outcome("ignored", "installation_repositories." + action);
    }
    touched: list[str] = [];
    for row in removed {
        if not isinstance(row, dict) {
            continue;
        }
        full_name = str(row.get("full_name") or "");
        if full_name in ctx.by_name {
            r = ctx.by_name[full_name];
            r.auto_sync = False;
            r.auto_done = False;
            r.auto_close = False;
            touched.append(full_name);
        }
    }
    if not touched {
        return delivery_outcome("untracked", "installation_repositories.removed");
    }
    return delivery_outcome("applied", ", ".join(touched));
}

impl apply_delivery(ctx: SyncContext, payload: dict[str, any]) -> dict[str, any] {
    kind = str(payload.get("event") or "");
    action = str(payload.get("action") or "");
    if kind == "installation" {
        return apply_installation(ctx, action);
    }
    if kind == "installation_repositories" {
        return apply_repo_access(ctx, action, payload.get("repositories_removed") or []);
    }
    item = payload.get("issue") or {};
    if kind == "pull_request" {
        item = payload.get("pull_request") or {};
    } elif kind == "sub_issues" {
        item = payload.get("parent_issue") or {};
    } elif kind == "pull_request_review" {
        item = payload.get("review") or {};
    }
    ctx.stamp = event_time(item if isinstance(item, dict) else {});
    if kind == "sub_issues" {
        return apply_family(
            ctx,
            action,
            payload.get("parent_issue") or {},
            payload.get("parent_issue_repo") or {},
            payload.get("sub_issue") or {},
            payload.get("sub_issue_repo") or {},
        );
    }
    repo = payload.get("repository") or {};
    full_name = str(repo.get("full_name") or "") if isinstance(repo, dict) else "";
    if full_name not in ctx.tracked {
        return delivery_outcome("untracked", full_name);
    }
    if kind == "issues" {
        return apply_issue(ctx, full_name, action, payload.get("issue") or {});
    }
    if kind == "pull_request" {
        return apply_pull(ctx, full_name, action, payload.get("pull_request") or {});
    }
    if kind == "pull_request_review" {
        return apply_review(
            ctx, full_name, payload.get("review") or {}, payload.get("pull_request") or {}
        );
    }
    return delivery_outcome("unsupported", kind + "." + action);
}

impl drain_deliveries(holder: Root, c: any, limit: int) -> dict[str, any] {
    counts: dict[str, any] = {"drained": 0, "applied": 0, "added": 0, "moved": 0, "failed": 0};
    if not isinstance(c, GithubConnection) or c.installation_id == 0 {
        return counts;
    }
    if root_for_installation(c.installation_id) != jid(holder) {
        return counts;
    }
    rows = pending_deliveries(c.installation_id, limit);
    if not rows {
        return counts;
    }
    ctx = sync_context(holder, c, "", now_iso());
    for row in rows {
        payload = row.get("payload") or {};
        kind = "";
        try {
            result = apply_delivery(ctx, payload if isinstance(payload, dict) else {});
            kind = str(result.get("outcome") or "");
            if kind == "applied" {
                counts["applied"] = counts["applied"] + 1;
            }
        } except Exception as e {
            kind = "failed";
            counts["failed"] = counts["failed"] + 1;
            log.warning(
                "deliveries: apply failed for "
                    + str(row.get("id"))
                    + ": "
                    + str(e)
                    + "; the poll repairs the row on the next sync",
            );
        }
        mark_delivered(str(row.get("id")), now_iso(), kind);
        counts["drained"] = counts["drained"] + 1;
    }
    log_imports(holder, ctx.filed, now_iso());
    counts["added"] = ctx.auto_added;
    counts["moved"] = ctx.auto_done_moves;
    purge_deliveries(c.installation_id, shift_day(today_iso(), -7));
    return counts;
}

impl refresh_repo_lists(ctx: SyncContext, full_name: str) -> bool {
    r = ctx.by_name[full_name];
    for kind in ["issues", "pulls"] {
        result = fetch_repo_page(ctx.token, full_name, kind, "open", 1);
        if not result["ok"] {
            mark_invalid(ctx.connection, result);
            return False;
        }
        data = result["data"];
        raw: list[any] = [];
        if isinstance(data, list) {
            raw = data;
        }
        keep_repo_list(jid(r), kind, "open", raw, ctx.stamp);
    }
    return True;
}

impl SyncGithub.refresh with Root entry {
    c = connection_of(here);
    if not isinstance(c, GithubConnection) or c.installation_id == 0 {
        report not_connected();
        disengage;
    }
    if c.status == "invalid" {
        report {"ok": False, "error": "invalid", "message": "Reconnect GitHub first."};
        disengage;
    }
    if not self.auto {
        acquire_sync_lease(jid(here), MANUAL_OWNER, SYNC_LEASE_SECONDS);
    }
    drained = int(drain_deliveries(here, c, DRAIN_LIMIT)["applied"]);
    cooldown = AUTO_SYNC_COOLDOWN_MINUTES;
    if minutes_since(installation_seen_at(c.installation_id)) < LIVE_WINDOW_MINUTES {
        cooldown = LIVE_SYNC_COOLDOWN_MINUTES;
    }
    if self.auto and minutes_since(c.last_sync_at) < cooldown {
        report sync_summary([0, 0, 0, 0, 0, 0, 0], False, "", c.last_sync_at, drained, cooldown);
        disengage;
    }
    token = token_of(c);
    if not token {
        report not_connected();
        disengage;
    }
    budget = SYNC_PAGE_BUDGET;
    if self.page_budget > 0 and self.page_budget < SYNC_PAGE_BUDGET {
        budget = self.page_budget;
    }
    ctx = sync_context(here, c, token, now_iso());
    pages = 0;
    scanned = 0;
    has_more = False;
    failure = "";
    if self.full {
        for full_name in ctx.tracked {
            ctx.by_name[full_name].issue_cursor = "";
        }
    }
    for full_name in ctx.tracked {
        r = ctx.by_name[full_name];
        cursor = r.issue_cursor;
        if not cursor and not r.auto_sync and not self.full {
            oldest = earliest_synced(here, full_name);
            if not oldest {
                continue;
            }
            cursor = oldest[0].gh_synced_at[:19] + "Z";
        }
        attached = [r <-:HasRepo:<- [?:Project]];
        repo_project = attached[0] if attached else None;
        page = 1;
        while True {
            if pages >= budget or clock() - ctx.started > SYNC_SECONDS_BUDGET {
                has_more = True;
                break;
            }
            params: dict[str, any] = {
                "state": "all",
                "per_page": 100,
                "page": page,
                "sort": "updated",
                "direction": "asc",
            };
            if cursor {
                params["since"] = cursor;
            }
            result = gh_request(token, "GET", "/repos/" + full_name + "/issues", params);
            pages = pages + 1;
            if not result["ok"] {
                mark_invalid(c, result);
                failure = str(result.get("message") or "GitHub did not answer.");
                break;
            }
            data = result["data"];
            if not isinstance(data, list) {
                break;
            }
            issue_numbers: list[int] = [];
            pr_numbers: list[int] = [];
            for item in data {
                if isinstance(item, dict) and int(item.get("number") or 0) > 0 {
                    if item.get("pull_request") {
                        pr_numbers.append(int(item.get("number") or 0));
                    } else {
                        issue_numbers.append(int(item.get("number") or 0));
                    }
                }
            }
            prefetch_issues(ctx, full_name, issue_numbers);
            prefetch_pulls(ctx, full_name, pr_numbers);
            newest = cursor;
            for item in data {
                if not isinstance(item, dict) {
                    continue;
                }
                scanned = scanned + 1;
                updated = str(item.get("updated_at") or "");
                if updated > newest {
                    newest = updated;
                }
                number = int(item.get("number") or 0);
                if number <= 0 {
                    continue;
                }
                key = full_name + "#" + str(number);
                if item.get("pull_request") {
                    apply_pr_item(ctx, full_name, key, item);
                    continue;
                }
                wants_family = apply_issue_item(ctx, r, repo_project, key, number, item);
                if wants_family
                    and ctx.family_calls < SUB_ISSUE_CAP
                    and clock() - ctx.started <= SYNC_SECONDS_BUDGET
                {
                    refresh_family(ctx, full_name, key, number);
                }
            }
            if newest > cursor {
                cursor = newest;
                r.issue_cursor = newest;
                page = 1;
            } else {
                page = page + 1;
            }
            if len(data) < 100 {
                break;
            }
        }
        if has_more or failure {
            break;
        }
    }
    lists = 0;
    if not has_more and not failure {
        for full_name in ctx.tracked {
            if clock() - ctx.started > SYNC_SECONDS_BUDGET {
                break;
            }
            if refresh_repo_lists(ctx, full_name) {
                lists = lists + 1;
            }
        }
    }
    if isinstance(c, GithubConnection) {
        c.last_sync_at = ctx.stamp;
    }
    log_imports(here, ctx.filed, now_iso());
    report sync_summary(
        [ctx.linked, ctx.refreshed, ctx.auto_added, ctx.auto_done_moves, scanned, pages, lists],
        has_more,
        failure,
        ctx.stamp,
        drained,
        cooldown,
        ctx.unfiled,
    );
}

impl sync_summary(
    counts: list[int],
    has_more: bool,
    failure: str,
    last_sync_at: str,
    drained: int = 0,
    cooldown: float = 0.0,
    unfiled: int = 0,
) -> dict[str, any] {
    return {
        "ok": True,
        "linked": counts[0],
        "refreshed": counts[1],
        "auto_added": counts[2],
        "auto_done": counts[3],
        "scanned": counts[4],
        "pages": counts[5],
        "drained": drained,
        "unfiled": unfiled,
        "lists": counts[6],
        "cooldown_minutes": cooldown,
        "has_more": has_more,
        "failure": failure,
        "last_sync_at": last_sync_at,
    };
}

impl repo_row_json(r: GhRepoRow) -> dict[str, any] {
    return {
        "full_name": r.full_name,
        "private": r.private,
        "description": r.description,
        "attached": r.attached,
    };
}

impl issue_row_json(r: GhIssueRow) -> dict[str, any] {
    return {
        "number": r.number,
        "title": r.title,
        "state": r.state,
        "labels": r.labels,
        "assignee": r.assignee,
        "html_url": r.html_url,
        "already_imported": r.already_imported,
        "imported_task_id": r.imported_task_id,
    };
}

impl pull_row_json(r: GhPrRow) -> dict[str, any] {
    return {
        "number": r.number,
        "title": r.title,
        "state": r.state,
        "author": r.author,
        "html_url": r.html_url,
        "linked_task_id": r.linked_task_id,
        "updated_at": r.updated_at,
    };
}
