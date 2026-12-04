impl catalogue_name(key: str) -> str {
    for known in AI_RESPONSIBILITIES {
        if known["key"] == key {
            return known["name"];
        }
    }
    return key;
}

impl unit_key(r: any) -> str {
    return "code_review" if isinstance(r, Agent) else r.key;
}

impl pr_of(t: Task) -> list[any] {
    link = t.pr_link.strip();
    marker = "github.com/";
    if marker in link and "/pull/" in link {
        rest = link.split(marker, 1)[1];
        parts = rest.split("/");
        if len(parts) >= 4 and parts[2] == "pull" {
            digits = "".join([ch for ch in parts[3] if ch.isdigit()]);
            if digits {
                return [parts[0] + "/" + parts[1], int(digits)];
            }
        }
    }
    if t.pr_number > 0 and t.gh_repo {
        return [t.gh_repo, t.pr_number];
    }
    return [];
}

impl note_queued(root_jid: str, stamp: str) {
    try {
        db = shared_store();
        if db is None {
            return;
        }
        db.rows(
            "INSERT INTO jac_docs (collection, id, doc) "
                + "VALUES (:c, :i, CAST(:d AS jsonb)) "
                + "ON CONFLICT (collection, id) DO UPDATE SET doc = EXCLUDED.doc",
            {
                "c": AI_QUEUE,
                "i": root_jid,
                "d": json.dumps({"root_jid": root_jid, "queued_at": stamp}),
            },
        );
    } except Exception as e {
        log.warning("ai queue: could not note " + root_jid + ": " + str(e));
    }
}

impl queue_responsibilities(
    holder: Root, t: Task, step: WorkflowStep, stamp: str, fresh_commit: bool = False
) -> str {
    wanted: list[any] = [];
    wanted.extend(responsibilities_on_step(holder, step));
    wanted.extend(agents_on_step(holder, step, t.project_id));
    if not wanted {
        return "";
    }
    names = ", ".join([catalogue_name(unit_key(r)).lower() for r in wanted]);
    if not ai_enabled(holder) {
        return " · AI " + names + " skipped: AI is off";
    }
    pr = pr_of(t);
    if not pr {
        return " · AI " + names + " skipped: no linked pull request";
    }
    box = agent_runs_box(holder);
    day = stamp[:10];
    queued: list[str] = [];
    fresh: dict[str, str] = {};
    skipped = "";
    for r in wanted {
        busy = [a.status for a in active_run(holder, jid(t), jid(r))];
        if "queued" in busy or (busy and not fresh_commit) {
            continue;
        }
        used = int(box.day_counts.get(day, 0));
        if used >= AGENT_LIMITS["daily_runs"] {
            skipped = " · AI " + names + " skipped: daily AI budget reached";
            break;
        }
        run = box ++> AgentRun(
            task_id=jid(t),
            responsibility_id=jid(r),
            key=unit_key(r),
            step_id=jid(step),
            run_key=agent_run_key(jid(t), jid(r), "queued:" + stamp),
            status="queued",
            pr_repo=str(pr[0]),
            pr_number=int(pr[1]),
            model=r.model,
            queued_at=stamp,
            next_try_at=stamp,
        );
        on_attached(holder, run);
        fresh[jid(run)] = "queued";
        box.day_counts = {day: used + 1};
        queued.append(catalogue_name(unit_key(r)).lower());
    }
    if queued {
        t.ai_queued_at = stamp;
        settle_ai(holder, t, fresh, stamp);
        note_queued(jid(holder), stamp);
        return " · Queued AI " + ", ".join(queued) + skipped;
    }
    return skipped;
}
