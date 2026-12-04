impl now_iso -> str {
    return datetime.datetime.now(datetime.timezone.utc).replace(tzinfo=None).isoformat() + "Z";
}

impl minutes_since(stamp: str) -> float {
    if not stamp {
        return 999999.0;
    }
    try {
        then = datetime.datetime.fromisoformat(stamp.replace("Z", ""));
    } except Exception {
        return 999999.0;
    }
    now = datetime.datetime.now(datetime.timezone.utc).replace(tzinfo=None);
    return (now - then).total_seconds() / 60.0;
}

impl shift_day(iso: str, days: int) -> str {
    if len(iso) < 10 {
        return iso;
    }
    try {
        d = datetime.date.fromisoformat(iso[:10]);
    } except Exception {
        return iso;
    }
    return (d + datetime.timedelta(days=days)).isoformat();
}

impl short_id -> str {
    return uuid.uuid4().hex[:12];
}

impl iso_day(value: str) -> str {
    if not value or len(value) < 10 {
        return "";
    }
    try {
        return datetime.date.fromisoformat(value[:10]).isoformat();
    } except Exception {
        return "";
    }
}

impl today_iso -> str {
    return now_iso()[:10];
}

impl clean_tags(raw: list[str]) -> list[str] {
    kept: list[str] = [];
    for t in raw {
        name = str(t).strip();
        if name and name not in kept {
            kept.append(name);
        }
    }
    return kept;
}

impl page_bounds(page: int, page_size: int, fallback: int, cap: int) -> tuple[int, int, int, int] {
    size = page_size if page_size > 0 else fallback;
    if size > cap {
        size = cap;
    }
    p = page if page > 0 else 1;
    start = (p - 1) * size;
    return (p, size, start, start + size);
}

impl done_cutoff(done_days: int) -> str {
    return shift_day(today_iso(), 0 - done_days) if done_days > 0 else "";
}

impl done_day(t: Task) -> str {
    day = (t.done_at or t.updated_at)[:10];
    made = t.created_at[:10];
    return made if made and day < made else day;
}

impl moved_to_done(t: Task) -> bool {
    return t.status == "Done" and not seeded_done(t);
}

impl ensure_tallies(holder: Root) {
    pending = [p for p in projects_of(holder) if not p.tallies_at];
    if not pending {
        return;
    }
    assigned: dict[str, list[str]] = {};
    for m in members_of(holder) {
        for t in [m <-:AssignedTo:<- [?:Task]] {
            key = jid(t);
            if key not in assigned {
                assigned[key] = [];
            }
            assigned[key].append(jid(m));
        }
    }
    stamp = now_iso();
    cats: list[str] = [];
    for p in pending {
        pid = jid(p);
        total = 0;
        done = 0;
        seeded = 0;
        for t in [p --> [?:Task]] {
            total = total + 1;
            if t.status == "Done" {
                if not t.done_at {
                    t.done_at = done_day(t);
                }
                done = done + 1;
                if seeded_done(t) {
                    seeded = seeded + 1;
                }
            }
            if t.project_id != pid {
                t.project_id = pid;
            }
            ids = assigned[jid(t)] if jid(t) in assigned else [];
            if t.assignee_ids != ids {
                t.assignee_ids = ids;
            }
            if t.category and t.category not in cats {
                cats.append(t.category);
            }
        }
        p.task_total = total;
        p.done_total = done;
        p.seeded_done_total = seeded;
        p.tallies_at = stamp;
    }
    for c in cats {
        note_category(holder, c);
    }
}

impl ensure_history(holder: Root) {
    stamp = now_iso();
    for p in projects_of(holder) {
        if p.history_at {
            continue;
        }
        added: dict[str, int] = {};
        finished: dict[str, int] = {};
        for t in [p --> [?:Task]] {
            days = history_days(t);
            for (counts, day) in [(added, days[0]), (finished, days[1])] {
                week = week_start(day);
                if week {
                    counts[week] = (counts[week] if week in counts else 0) + 1;
                }
            }
        }
        p.week_added = added;
        p.week_finished = finished;
        p.history_at = stamp;
    }
}

impl ensure_keys(holder: Root) -> bool {
    stamp = now_iso();
    filled = False;
    for p in projects_of(holder) {
        if p.keys_at {
            continue;
        }
        for t in [p --> [?:Task]] {
            t.keep_keys();
        }
        p.keys_at = stamp;
        filled = True;
    }
    return filled;
}

impl order_working(rows: list[Task]) {
    rows.sort(key=lambda (t: Task) { t.sort_order });
}

impl ensure_arrows(holder: Root) {
    boxes = [holder --> [?:WorkflowSteps]];
    if not boxes or boxes[0].arrows_at {
        return;
    }
    for s in [boxes[0] --> [?:WorkflowStep]] {
        if any(["trigger_label" in t for t in s.transitions]) {
            s.transitions = [renamed_arrow(t) for t in s.transitions];
        }
    }
    boxes[0].arrows_at = now_iso();
}

impl renamed_arrow(t: dict[str, str]) -> dict[str, str] {
    if "trigger_label" not in t {
        return t;
    }
    out = {k: v for (k, v) in t.items() if k != "trigger_label"};
    out["github_label"] = t.get("github_label", "") or t["trigger_label"];
    out["keep_label"] = t.get("keep_label", "");
    return out;
}
