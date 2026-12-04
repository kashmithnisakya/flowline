impl _days_between(earlier: str, later: str) -> int {
    if len(earlier) < 10 or len(later) < 10 {
        return 0;
    }
    gap = _ordinal(later) - _ordinal(earlier);
    return gap if gap > 0 else 0;
}

impl _ordinal(iso: str) -> int {
    y = int(iso[0:4]);
    m = int(iso[5:7]);
    d = int(iso[8:10]);
    return y * 365 + m * 31 + d;
}

impl _today -> str {
    return now_iso()[:10];
}

impl _reasons_between(
    holder: Root, open: list[Task], since: str, until: str
) -> dict[str, tuple[str, str]] {
    out: dict[str, tuple[str, str]] = {};
    for t in open {
        if t.status != "Blocked" {
            continue;
        }
        reason = "";
        when = "";
        for row in blocked_lines(holder, jid(t), since, until) {
            stamp = row.at or row.date;
            if stamp >= when {
                reason = row.notes;
                when = stamp;
            }
        }
        out[jid(t)] = (reason, when);
    }
    return out;
}

impl _blocked_items(
    open: list[Task], names: TaskNames, reasons: dict[str, tuple[str, str]]
) -> list[BlockedItem] {
    stuck = [t for t in open if t.status == "Blocked"];
    stuck.sort(key=lambda (t: Task) { jid(t); });
    order_attention(stuck);
    rows: list[BlockedItem] = [];
    for t in stuck {
        (reason, since) = reasons[jid(t)] if jid(t) in reasons else ("", "");
        rows.append(
            BlockedItem(
                task_id=jid(t),
                title=t.title,
                project=names.project_of(t),
                assignees=names.named(t),
                reason=reason or t.notes,
                since=since[:10] if since else t.updated_at[:10],
            ),
        );
    }
    return rows;
}

impl _review_items(open: list[Task], names: TaskNames, today: str) -> list[ReviewItem] {
    rows: list[ReviewItem] = [];
    for t in open {
        if t.status != "Review" {
            continue;
        }
        rows.append(
            ReviewItem(
                task_id=jid(t),
                title=t.title,
                project=names.project_of(t),
                reviewer=t.reviewer_name,
                review_due=t.review_due,
                pr_link=t.pr_link,
                waiting_days=_days_between(t.updated_at[:10], today),
            ),
        );
    }
    rows.sort(key=lambda (r: ReviewItem) { -r.waiting_days });
    return rows;
}

impl _aging_items(open: list[Task], names: TaskNames, today: str) -> list[AgingItem] {
    rows: list[AgingItem] = [];
    for t in open {
        idle = _days_between(t.updated_at[:10], today);
        if idle >= STALE_AFTER_DAYS {
            rows.append(
                AgingItem(
                    task_id=jid(t),
                    title=t.title,
                    project=names.project_of(t),
                    status=t.status,
                    assignees=names.named(t),
                    idle_days=idle,
                ),
            );
        }
    }
    rows.sort(key=lambda (a: AgingItem) { -a.idle_days });
    return rows;
}

impl _overdue_items(open: list[Task], names: TaskNames, today: str) -> list[OverdueItem] {
    rows: list[OverdueItem] = [];
    for t in open {
        if not (t.due_date and t.due_date < today) {
            continue;
        }
        rows.append(
            OverdueItem(
                title=t.title,
                project=names.project_of(t),
                assignees=names.named(t),
                due_date=t.due_date,
                status=t.status,
            ),
        );
    }
    return rows;
}

impl build_snapshot(holder: Root, from_date: str, to_date: str) -> Snapshot {
    ensure_tallies(holder);
    today = _today();
    open = open_tasks(holder);
    done_period = [
        t
        for t in done_since(holder, from_date)
        if moved_to_done(t) and done_day(t) >= from_date
    ];
    members = [m for m in members_of(holder) if m.active];
    projects = [p for p in projects_of(holder) if p.active];
    days = days_newest_first(holder, from_date, to_date);
    entries = range_rows(days, 0, ACTIVITY_LINES);
    entries.reverse();
    logged = range_total(days);
    logged_by: dict[str, int] = {};
    for day in days {
        for name in day.member_counts {
            logged_by[name] = (logged_by[name] if name in logged_by else 0)
                + day.member_counts[name];
        }
    }
    names = task_names(holder);

    blocked = _blocked_items(open, names, _reasons_between(holder, open, from_date, to_date));
    review_queue = _review_items(open, names, today);
    aging = _aging_items(open, names, today);
    overdue = _overdue_items(open, names, today);

    people: list[PersonStat] = [];
    for m in members {
        shown = m.full_name();
        mid = jid(m);
        mine_open = [t for t in open if mid in t.assignee_ids];
        people.append(
            PersonStat(
                name=shown,
                roles=", ".join(member_roles(m)),
                tags=", ".join(m.tags),
                open_tasks=len(mine_open),
                done_in_period=len([t for t in done_period if mid in t.assignee_ids]),
                log_entries=logged_by[shown] if shown in logged_by else 0,
                blocked=len([t for t in mine_open if t.status == "Blocked"]),
            ),
        );
    }

    project_stats: list[ProjectStat] = [];
    for p in projects {
        pid = jid(p);
        mine = [t for t in open if t.project_id == pid];
        project_stats.append(
            ProjectStat(
                name=p.name,
                total=p.task_total,
                done=p.done_total,
                active=len([t for t in mine if t.status in ACTIVE_STATUSES]),
                blocked=len([t for t in mine if t.status == "Blocked"]),
            ),
        );
    }

    activity: list[ActivityLine] = [];
    for e in entries {
        activity.append(
            ActivityLine(
                date=e.date,
                who=e.member_name,
                what=e.activity,
                task=e.task_title,
                project=e.project_name,
            ),
        );
    }

    return Snapshot(
        generated_at=now_iso(),
        period_from=from_date,
        period_to=to_date,
        org_members=len(members),
        active_projects=len(projects),
        open_tasks=len(open),
        done_in_period=len(done_period),
        log_entries_in_period=logged,
        blocked=blocked,
        review_queue=review_queue,
        aging=aging,
        overdue=overdue,
        people=people,
        projects=project_stats,
        activity=activity,
    );
}

impl OverviewSnapshot.build with Root entry {
    ensure_tallies(here);
    ensure_history(here);
    today = _today();
    open = open_tasks(here);
    week_done = done_since(here, week_of(self.monday));
    names = task_names(here);
    flagged = [t for t in open if needs_attention(t, today)];
    flagged.sort(key=lambda (t: Task) { jid(t); });
    order_attention(flagged);
    members: list[MemberView] = [];
    for m in members_of(here) {
        members.append(member_view(m));
    }
    members.sort(key=lambda (m: MemberView) { m.name });
    projects = projects_of(here);
    projects.sort(key=lambda (p: Project) { p.name });
    cap = self.attention_size;
    report OverviewData(
        counts=task_totals(here, open, week_done, names, self.monday),
        logs=log_totals(here, self.monday),
        attention=rows_from(names, flagged[:cap]),
        attention_total=len(flagged),
        members=members,
        projects=projects,
        review_queue=_review_items(open, names, today)[:cap],
        aging=_aging_items(open, names, today)[:cap],
        blocked=_blocked_items(
            open, names, _reasons_between(here, open, self.from_date or today, today)
        )[:cap],
    );
}

impl Digest.build with Root entry {
    today = _today();
    start = self.from_date or today;
    end = self.to_date or today;
    report build_snapshot(here, start, end);
}
