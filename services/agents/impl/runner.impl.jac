impl knob(name: str, fallback: int, floor: int) -> int {
    raw = os.environ.get(name) or "";
    value = fallback;
    if raw {
        try {
            value = int(raw);
        } except Exception {
            value = fallback;
        }
    }
    return value if value >= floor else floor;
}

impl stamp_after(seconds: int) -> str {
    when = datetime.datetime.now(datetime.timezone.utc).replace(tzinfo=None)
        + datetime.timedelta(seconds=seconds);
    return when.isoformat() + "Z";
}

impl due_runs(holder: Root, now: str) -> list[AgentRun] {
    due: list[AgentRun] = [];
    for box in [holder --> [?:AgentRuns]] {
        for r in [box --> [?:AgentRun, status == "queued"]] {
            if not r.next_try_at or r.next_try_at <= now {
                due.append(r);
            }
        }
        for r in [box --> [?:AgentRun, status == "running"]] {
            if r.lease_until and r.lease_until < now {
                due.append(r);
            }
        }
    }
    due.sort(key=lambda (r: AgentRun) { jid(r) });
    due.sort(key=lambda (r: AgentRun) { r.queued_at });
    return due;
}

impl finish(holder: Root, run: AgentRun, status: str, why: str, stamp: str) {
    run.status = status;
    run.error = why;
    run.lease_until = "";
    run.finished_at = stamp;
    t = resolve(run.task_id);
    if isinstance(t, Task) and owned(holder, t) {
        note_ai_outcome(t, run);
    }
    if status == "failed" and isinstance(t, Task) and owned(holder, t) {
        record_task_event(
            holder, t, "AI " + catalogue_name(run.key).lower() + " failed · " + why, stamp
        );
    }
}

impl settle_tasks(holder: Root, moved: list[AgentRun], stamp: str) {
    by_task: dict[str, dict[str, str]] = {};
    for run in moved {
        if run.task_id not in by_task {
            by_task[run.task_id] = {};
        }
        by_task[run.task_id][jid(run)] = run.status;
    }
    for tid in by_task {
        t = resolve(tid);
        if isinstance(t, Task) and owned(holder, t) {
            settle_ai(holder, t, by_task[tid], stamp);
        }
    }
}

impl has_open(holder: Root) -> bool {
    for box in [holder --> [?:AgentRuns]] {
        if [box --> [?:AgentRun, status == "queued"]]
            or [box --> [?:AgentRun, status == "running"]]
        {
            return True;
        }
    }
    return False;
}

impl agent_brief(a: Agent) -> str {
    return (a.prompt + "\n\n" + a.rules).strip();
}

impl run_mode(r: any) -> str {
    if isinstance(r, Agent) {
        return "request_changes"
            if "move_task" in r.tools and r.access.get("write", False)
            else "comment";
    }
    return r.mode;
}

impl claim(holder: Root) -> dict[str, any] {
    now = stamp_after(0);
    left = has_open(holder);
    jobs: list[dict[str, any]] = [];
    moved: list[AgentRun] = [];
    installation = 0;
    conns = [holder --> [?:GithubConnection]];
    c = conns[0] if conns else None;
    if isinstance(c, GithubConnection) and c.installation_id and c.status != "invalid" {
        installation = c.installation_id;
    }
    for run in due_runs(holder, now) {
        if len(jobs) >= RUNS_PER_TICK {
            break;
        }
        moved.append(run);
        t = resolve(run.task_id);
        r = resolve(run.responsibility_id);
        if not isinstance(t, Task) or not owned(holder, t) {
            finish(holder, run, "skipped", "The task is gone.", now);
            continue;
        }
        instructions = "";
        mode = "";
        model = "";
        creds: dict[str, any] = {};
        if isinstance(r, Responsibility) and owned(holder, r) and r.enabled {
            instructions = r.instructions;
            mode = r.mode;
            model = r.model;
        } elif isinstance(r, Agent) and owned(holder, r) and r.enabled and agent_reviews(r) {
            creds = provider_credentials(holder, r.model);
            if not creds["ok"] {
                finish(holder, run, "failed", str(creds["error"]), now);
                continue;
            }
            if not tokens_left(holder) {
                finish(holder, run, "skipped", "The daily token budget is used up.", now);
                continue;
            }
            instructions = agent_brief(r);
            mode = run_mode(r);
            model = str(creds["model"]);
        } else {
            finish(holder, run, "skipped", "The responsibility is off or gone.", now);
            continue;
        }
        if not installation {
            finish(holder, run, "failed", "GitHub is not connected.", now);
            continue;
        }
        reviewed = [
            x.head_sha
            for x in runs_of_task(holder, run.task_id)
            if x.responsibility_id == run.responsibility_id and x.status == "done" and x.head_sha
        ];
        run.status = "running";
        run.attempts = run.attempts + 1;
        run.started_at = now;
        run.lease_until = stamp_after(LEASE_SECONDS);
        jobs.append({
            "run_id": jid(run),
            "attempt": run.attempts,
            "installation": installation,
            "repo": run.pr_repo,
            "pr_number": run.pr_number,
            "intent": t.title + "\n\n" + note_lead(t.notes),
            "instructions": instructions,
            "mode": mode,
            "model": model,
            "api_key": str(creds.get("api_key") or ""),
            "api_base": str(creds.get("api_base") or ""),
            "reviewed": reviewed,
        });
    }
    settle_tasks(holder, moved, now);
    return {"jobs": jobs, "left": left};
}

impl ask(job: dict[str, any]) -> dict[str, any] {
    started = time.monotonic();
    token = installation_token(int(job["installation"]));
    if not token {
        return {"job": job, "error": "GitHub is not connected.", "retryable": False, "ms": 0};
    }
    try {
        out = review_pr(
            token=token,
            repo=job["repo"],
            pr_number=job["pr_number"],
            intent=job["intent"],
            instructions=job["instructions"],
            mode=job["mode"],
            model=job["model"],
            reviewed=job["reviewed"],
            api_key=job["api_key"],
            api_base=job["api_base"],
        );
        return {"job": job, "out": out, "ms": int((time.monotonic() - started) * 1000)};
    } except RemoteError as e {
        log.warning("ai runner: review service unavailable: " + str(e));
        return {
            "job": job,
            "error": "The review service is not answering.",
            "retryable": True,
            "ms": int((time.monotonic() - started) * 1000),
        };
    } except Exception as e {
        log.warning("ai runner: review raised " + type(e).__name__ + ": " + str(e));
        return {
            "job": job,
            "error": "The review stopped unexpectedly.",
            "retryable": True,
            "ms": int((time.monotonic() - started) * 1000),
        };
    }
}

impl answer(root_jid: str, job: dict[str, any]) {
    res = ask(job);
    res["root_jid"] = root_jid;
    with answers {
        answered.append(res);
    }
}

impl send_back(holder: Root, run: AgentRun, t: Task, stamp: str) {
    r = resolve(run.responsibility_id);
    if run.verdict != "request_changes"
        or not (isinstance(r, Responsibility) or isinstance(r, Agent))
        or run_mode(r) != "request_changes"
        or not run.step_id
        or t.step_id != run.step_id
    {
        return;
    }
    t.pr_review_state = "changes_requested";
    t.pr_review_at = stamp;
    why = "AI " + catalogue_name(run.key).lower() + " requested changes";
    if not follow_trigger(holder, t, "changes_requested", [], why, stamp, {}) {
        step = resolve(t.step_id);
        if isinstance(step, WorkflowStep)
            and not [a for a in step.transitions if a.get("trigger", "") == "changes_requested"]
        {
            record_task_event(
                holder,
                t,
                why + " · no arrow out of " + step.name + " sends work back on changes requested",
                stamp,
            );
        }
    }
}

impl apply(holder: Root, results: list[dict[str, any]]) {
    now = stamp_after(0);
    moved: list[AgentRun] = [];
    for res in results {
        job = res["job"];
        run = resolve(job["run_id"]);
        if not isinstance(run, AgentRun)
            or not owned(holder, run)
            or run.status != "running"
            or run.attempts != job["attempt"]
        {
            continue;
        }
        moved.append(run);
        out: any = res.get("out");
        ok = out is not None and bool(out.ok);
        error = str(out.error) if out is not None else str(res.get("error") or "");
        retryable = bool(out.retryable) if out is not None else bool(res.get("retryable"));
        if out is not None and out.head_sha {
            run.head_sha = out.head_sha;
        }
        outcome = "";
        if ok and out.verdict == "skipped" {
            finish(holder, run, "skipped", str(out.summary), now);
            outcome = "skipped";
        } elif ok {
            run.status = "done";
            run.verdict = out.verdict;
            run.summary = out.summary;
            run.comments = out.comments;
            run.blocking = out.blocking;
            run.review_url = out.review_url;
            run.model = out.model or run.model;
            run.tokens_in = out.tokens_in;
            run.tokens_out = out.tokens_out;
            run.cost_usd = out.cost_usd;
            if isinstance(resolve(run.responsibility_id), Agent) {
                note_tokens(holder, int(out.tokens_in) + int(out.tokens_out));
            }
            run.error = "";
            run.lease_until = "";
            run.finished_at = now;
            run.run_key = agent_run_key(run.task_id, run.responsibility_id, run.head_sha);
            t = resolve(run.task_id);
            if isinstance(t, Task) and owned(holder, t) {
                note_ai_outcome(t, run);
                record_task_event(
                    holder,
                    t,
                    "AI "
                        + catalogue_name(run.key).lower()
                        + " · "
                        + str(run.comments)
                        + " comments, "
                        + str(run.blocking)
                        + " blocking",
                    now,
                );
                send_back(holder, run, t, now);
            }
            outcome = "done";
        } elif retryable and run.attempts < AGENT_LIMITS["max_attempts"] {
            run.status = "queued";
            run.error = error;
            run.lease_until = "";
            step = BACKOFF_STEPS[min(run.attempts, len(BACKOFF_STEPS)) - 1];
            run.next_try_at = stamp_after(BACKOFF_SECONDS * step);
            outcome = "retry";
        } else {
            finish(holder, run, "failed", error, now);
            outcome = "failed";
        }
        note_run(
            run.key,
            outcome,
            int(res.get("ms") or 0),
            jid(holder),
            run.tokens_in if outcome == "done" else 0,
            run.tokens_out if outcome == "done" else 0,
            run.cost_usd if outcome == "done" else 0.0,
        );
        log.info(
            "ai run workspace="
                + jid(holder)
                + " run="
                + jid(run)
                + " key="
                + run.key
                + " attempt="
                + str(run.attempts)
                + " outcome="
                + outcome
                + " ms="
                + str(res.get("ms") or 0)
                + " tokens="
                + str(run.tokens_in + run.tokens_out)
                + " cost_usd="
                + str(round(run.cost_usd, 6)),
        );
    }
    settle_tasks(holder, moved, now);
}

impl settle_answers {
    taken: list[dict[str, any]] = [];
    with answers {
        taken = list(answered);
        answered.clear();
    }
    if not taken {
        return;
    }
    by_root: dict[str, list[dict[str, any]]] = {};
    for res in taken {
        key = str(res["root_jid"]);
        if key not in by_root {
            by_root[key] = [];
        }
        by_root[key].append(res);
    }
    owner = lease_owner();
    for root_jid in by_root {
        results = by_root[root_jid];
        try {
            holder = workspace_root(root_jid);
            if holder is not None {
                apply(holder, results);
                commit();
            }
        } except StoreConflict as e {
            log.info("ai runner: " + root_jid + " answers wait a tick: " + str(e));
            with answers {
                answered.extend(results);
            }
            continue;
        } except Exception as e {
            log.warning("ai runner: " + root_jid + " raised " + type(e).__name__ + ": " + str(e));
        }
        left = asked.get(root_jid, 0) - len(results);
        if left > 0 {
            asked[root_jid] = left;
        } else {
            asked.pop(root_jid, None);
            release_lease("ai:" + root_jid, owner);
        }
    }
}

impl start_workspace(root_jid: str) -> bool {
    holder = workspace_root(root_jid);
    if holder is None {
        drop_queued(root_jid);
        return False;
    }
    claimed = claim(holder);
    commit();
    jobs: list[dict[str, any]] = claimed["jobs"];
    if not jobs {
        if not claimed["left"] {
            drop_queued(root_jid);
        }
        return False;
    }
    asked[root_jid] = len(jobs);
    for job in jobs {
        threading.Thread(
            target=answer, args=(root_jid, job), name="ai-review", daemon=True
        ).start();
    }
    return True;
}

impl claim_due {
    owner = lease_owner();
    for root_jid in queued_workspaces(WORKSPACES_PER_TICK) {
        if root_jid in asked {
            continue;
        }
        if sum(asked.values()) >= REVIEWS_AT_ONCE {
            break;
        }
        if not acquire_lease("ai:" + root_jid, LEASE_SECONDS, owner) {
            continue;
        }
        held = False;
        try {
            held = start_workspace(root_jid);
        } except Exception as e {
            log.warning("ai runner: " + root_jid + " raised " + type(e).__name__ + ": " + str(e));
        } finally {
            if not held {
                release_lease("ai:" + root_jid, owner);
            }
        }
    }
}

impl run_ai_reviews {
    settle_answers();
    now = time.monotonic();
    if last_tick > 0.0 and now - last_tick < float(INTERVAL_SECONDS) {
        return;
    }
    last_tick = now;
    if os.environ.get("FLOWLINE_AGENTS_PAUSED") == "1" {
        log.info("ai runner: paused by FLOWLINE_AGENTS_PAUSED, queued runs wait");
        return;
    }
    claim_due();
}
