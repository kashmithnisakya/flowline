impl refusal(error: str, message: str) -> dict[str, any] {
    return {"ok": False, "error": error, "message": message};
}

impl catalogue_entry(key: str) -> dict[str, any] {
    for item in AI_RESPONSIBILITIES {
        if item["key"] == key {
            return item;
        }
    }
    return {};
}

impl settings_problem(key: str, mode: str, instructions: str, model: str) -> dict[str, any] {
    known = catalogue_entry(key);
    if not known {
        return refusal("unknown_key", "There is no AI responsibility called " + key + ".");
    }
    if mode not in known["modes"] {
        return refusal("bad_mode", known["name"] + " cannot run in " + mode + " mode.");
    }
    if len(instructions.strip()) > AGENT_LIMITS["max_instructions"] {
        return refusal(
            "too_long",
            "Instructions are limited to " + str(AGENT_LIMITS["max_instructions"]) + " characters.",
        );
    }
    named = model.strip();
    if len(named) > MODEL_NAME_MAX {
        return refusal("bad_model", "That model name is too long.");
    }
    for ch in named {
        if not (ch.isalnum() or ch in "-_.:/@") {
            return refusal("bad_model", "That model name has characters a model name never has.");
        }
    }
    return {};
}

impl kept_steps(holder: Root, ids: list[str]) -> list[str] {
    out: list[str] = [];
    for sid in ids {
        target = resolve(sid);
        if isinstance(target, WorkflowStep) and owned(holder, target) and jid(target) not in out {
            out.append(jid(target));
        }
    }
    return out;
}

impl read_ai(holder: Root) -> AiSettings {
    enabled = False;
    enabled_at = "";
    for box in [holder --> [?:AgentRuns]] {
        if box.enabled {
            enabled = True;
            enabled_at = box.enabled_at;
        }
    }
    rows: list[ResponsibilityView] = [];
    for roles in [holder --> [?:Roles]] {
        for r in [roles --> [?:Role]] {
            for x in [r --> [?:Responsibility]] {
                rows.append(responsibility_view(x, jid(r)));
            }
        }
    }
    return AiSettings(enabled=enabled, enabled_at=enabled_at, responsibilities=rows);
}

impl ListResponsibilities.start with Root entry {
    report read_ai(here);
}

impl SetAiEnabled.start with Root entry {
    visit agent_runs_box(here);
}

impl SetAiEnabled.turn with AgentRuns entry {
    if self.enabled and not here.enabled {
        here.enabled_at = now_iso();
    }
    here.enabled = self.enabled;
    report {"ok": True, "enabled": here.enabled, "enabled_at": here.enabled_at};
}

impl SaveResponsibility.start with Root entry {
    problem = settings_problem(self.key, self.mode, self.instructions, self.model);
    if problem {
        report problem;
        disengage;
    }
    target = resolve(self.responsibility_id or self.role_id);
    if self.responsibility_id and isinstance(target, Responsibility) and owned(here, target) {
        chosen: Responsibility = target;
        visit [chosen];
    } elif not self.responsibility_id and isinstance(target, Role) and owned(here, target) {
        role: Role = target;
        visit [role];
    } else {
        report refusal("not_found", "Unknown role or responsibility.");
    }
}

impl SaveResponsibility.create with Role entry {
    same = [here --> [?:Responsibility, key == self.key]];
    target: Responsibility | None = same[0] if same else None;
    if target is None {
        target = here ++> Responsibility(key=self.key, created_at=now_iso());
        on_attached(root, target);
    }
    self.apply(root, target);
    report {"ok": True, "responsibility": encode(responsibility_view(target, jid(here)))};
    disengage;
}

impl SaveResponsibility.update with Responsibility entry {
    if here.key != self.key {
        report refusal("key_fixed", "A responsibility keeps its key.");
        disengage;
    }
    self.apply(root, here);
    report {"ok": True, "responsibility": encode(responsibility_view(here))};
    disengage;
}

impl SaveResponsibility.apply(holder: Root, r: Responsibility) {
    r.enabled = self.enabled;
    r.on_steps = kept_steps(holder, self.on_steps);
    r.instructions = self.instructions.strip();
    r.mode = self.mode;
    r.model = self.model.strip();
    r.updated_at = now_iso();
}

impl DeleteResponsibility.start with Root entry {
    target = resolve(self.responsibility_id);
    if isinstance(target, Responsibility) and owned(here, target) {
        chosen: Responsibility = target;
        visit [chosen];
    } else {
        report refusal("not_found", "Unknown responsibility.");
    }
}

impl DeleteResponsibility.remove with Responsibility entry {
    gone = jid(here);
    doomed = here;
    del doomed;
    report {"ok": True, "deleted": gone};
    disengage;
}

impl ListRuns.start with Root entry {
    visit [here --> [?:AgentRuns]] else {
        report [];
    }
}

impl ListRuns.gather with AgentRuns entry {
    runs = [here --> [?:AgentRun, task_id == self.task_id]] if self.task_id else [];
    runs.sort(key=lambda (r: AgentRun) { jid(r) }, reverse=True);
    runs.sort(key=lambda (r: AgentRun) { r.queued_at }, reverse=True);
    report [agent_run_view(r) for r in runs];
}

impl attention_runs(box: AgentRuns) -> list[AgentRun] {
    since = shift_day(today_iso(), -ATTENTION_DAYS);
    out = list([box --> [?:AgentRun, status == "failed", queued_at >= since]]);
    out.extend([box --> [?:AgentRun, verdict == "request_changes", queued_at >= since]]);
    out.sort(key=lambda (r: AgentRun) { jid(r) }, reverse=True);
    out.sort(key=lambda (r: AgentRun) { r.queued_at }, reverse=True);
    return out;
}

impl ListAgentRuns.start with Root entry {
    visit [here --> [?:AgentRuns]] else {
        report AgentRunPage(rows=[], daily_limit=AGENT_LIMITS["daily_runs"]);
    }
}

impl ListAgentRuns.gather with AgentRuns entry {
    (_, size, start, stop) = page_bounds(self.page, self.page_size, RUNS_PAGE, RUNS_PAGE_MAX);
    found: list[AgentRun] = attention_runs(here) if self.attention else [here --> [?:AgentRun]];
    if not self.attention {
        found.sort(key=lambda (r: AgentRun) { r.queued_at }, reverse=True);
    }
    found = found[start:stop + 1];
    names: dict[str, str] = {};
    for p in projects_of(root) {
        names[jid(p)] = p.name;
    }
    rows: list[AgentRunLine] = [];
    for r in found[:size] {
        t = resolve(r.task_id);
        known = isinstance(t, Task);
        rows.append(
            AgentRunLine(
                **vars(agent_run_view(r)),
                task_title=t.title if known else "",
                project_name=names.get(t.project_id, "") if known else "",
            ),
        );
    }
    report AgentRunPage(
        rows=rows,
        has_more=len(found) > size,
        runs_today=int(here.day_counts.get(now_iso()[:10], 0)),
        daily_limit=AGENT_LIMITS["daily_runs"],
    );
}

impl find_run.locate with Root entry {
    target = resolve(self.run_id);
    if isinstance(target, AgentRun) and owned(here, target) {
        chosen: AgentRun = target;
        visit [chosen];
    } else {
        report refusal("not_found", "Unknown run.");
    }
}

impl settle_run_task(holder: Root, run: AgentRun, stamp: str) {
    t = resolve(run.task_id);
    if isinstance(t, Task) and owned(holder, t) {
        note_ai_outcome(t, run);
        settle_ai(holder, t, {jid(run): run.status}, stamp);
    }
}

impl RetryRun.retry with AgentRun entry {
    if here.status not in ["failed", "skipped", "cancelled"] {
        report refusal("not_retryable", "Only a failed, skipped or cancelled run can run again.");
        disengage;
    }
    if not ai_enabled(root) {
        report refusal("ai_off", "AI is turned off for this workspace.");
        disengage;
    }
    stamp = now_iso();
    here.status = "queued";
    here.error = "";
    here.queued_at = stamp;
    here.next_try_at = stamp;
    here.lease_until = "";
    here.attempts = 0;
    here.started_at = "";
    here.finished_at = "";
    settle_run_task(root, here, stamp);
    note_queued(jid(root), stamp);
    report {"ok": True, "run": encode(agent_run_view(here))};
    disengage;
}

impl CancelRun.cancel with AgentRun entry {
    if here.status not in ["queued", "running"] {
        report refusal("not_cancellable", "Only a queued or running run can be cancelled.");
        disengage;
    }
    stamp = now_iso();
    here.status = "cancelled";
    here.error = "Cancelled.";
    here.lease_until = "";
    here.finished_at = stamp;
    settle_run_task(root, here, stamp);
    report {"ok": True, "run": encode(agent_run_view(here))};
    disengage;
}

impl CheckReviewService.check with Root entry {
    started = time.monotonic();
    try {
        answer = review_ping();
        report {"ok": answer.ok, "ms": int((time.monotonic() - started) * 1000)};
    } except RemoteError as e {
        log.warning("review service unavailable: " + str(e));
        report refusal("unavailable", "The review service is not answering.");
    }
}
