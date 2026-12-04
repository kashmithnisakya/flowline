impl status_for_step(holder: Root, step_id: str) -> str {
    step = resolve(step_id);
    if not isinstance(step, WorkflowStep) or not owned(holder, step) {
        return "";
    }
    return KIND_STATUS[step.kind] if step.kind in KIND_STATUS else "In Progress";
}

impl handoff_target(holder: Root, task: Task, step: WorkflowStep) -> list[Member] {
    role = step.owner.strip() if step.owner else "";
    if not role or role == "anyone" {
        return [];
    }
    owning = [task <-- [?:Project]];
    if not owning {
        return [];
    }
    project = owning[0];
    holders: list[Member] = [];
    for r in roles_of(holder) {
        if r.name != role {
            continue;
        }
        for m in [r <-:HasRole:<-] {
            if m.active and [edge m ->:OnProject:-> project] {
                holders.append(m);
            }
        }
    }
    if len(holders) != 1 {
        return [];
    }
    return holders;
}

impl landing_tail(
    holder: Root, t: Task, handed: list[Member], was: str, from_step: str, moved_by: str
) -> str {
    tail = "";
    if handed {
        target = handed[0];
        already = [t ->:AssignedTo:->];
        if len(already) != 1 or jid(already[0]) != jid(target) {
            t.assignee_ids = link_assignees(holder, t, [jid(target)]);
            tail = tail + " · " + target.full_name();
        }
    }
    if (t.status == "Done") != (was == "Done") {
        wrote = sync_issue_state(holder, t, t.status == "Done", t.updated_at);
        if wrote {
            tail = tail + " · " + wrote;
        }
    }
    labelled = sync_step_labels(holder, t, from_step, t.step_id, moved_by);
    if labelled {
        tail = tail + " · " + labelled;
    }
    if t.step_id and t.step_id != from_step {
        landed = resolve(t.step_id);
        if isinstance(landed, WorkflowStep) and owned(holder, landed) {
            tail = tail + queue_responsibilities(holder, t, landed, t.updated_at);
        }
    }
    return tail;
}

impl land_on_step(
    holder: Root,
    t: Task,
    step: WorkflowStep,
    why: str,
    stamp: str,
    peaks: dict[str, float],
    moved_by: str,
) {
    sid = jid(step);
    if sid not in peaks {
        top = step_column_peak(holder, sid);
        peaks[sid] = top[0].sort_order if top else 0.0;
    }
    peaks[sid] = peaks[sid] + 1024.0;
    handed = handoff_target(holder, t, step);
    was = t.status;
    from_step = t.step_id;
    t.step_id = sid;
    t.set_status(KIND_STATUS[step.kind] if step.kind in KIND_STATUS else "In Progress", stamp);
    t.sort_order = peaks[sid];
    t.updated_at = stamp;
    tail = landing_tail(holder, t, handed, was, from_step, moved_by);
    record_task_event(holder, t, "Moved to " + step.name + " · " + why + tail, stamp);
}

impl follow_trigger(
    holder: Root,
    t: Task,
    trigger: str,
    added: list[str],
    why: str,
    stamp: str,
    peaks: dict[str, float],
) -> bool {
    ensure_arrows(holder);
    source = resolve(t.step_id) if t.step_id else None;
    if not isinstance(source, WorkflowStep) or not owned(holder, source) {
        return False;
    }
    fresh = [a.strip().lower() for a in added];
    for tr in source.transitions {
        if tr.get("trigger", "") != trigger {
            continue;
        }
        if trigger == "label" and tr.get("github_label", "").strip().lower() not in fresh {
            continue;
        }
        target = resolve(tr["to"]);
        if not isinstance(target, WorkflowStep) or not owned(holder, target) {
            continue;
        }
        refused = target.refusal(t.due_date, t.pr_link);
        if refused {
            record_task_event(holder, t, "Stayed on " + source.name + " · " + refused, stamp);
            return False;
        }
        land_on_step(
            holder,
            t,
            target,
            why,
            stamp,
            peaks,
            tr.get("github_label", "") if trigger == "label" else "",
        );
        return True;
    }
    return False;
}

impl title_rank(title: str, needle: str) -> int {
    low = title.lower().strip();
    if low == needle {
        return 0;
    }
    if low.startswith(needle) {
        return 1;
    }
    return 2;
}

impl needs_attention(t: Task, today: str) -> bool {
    if t.status == "Done" {
        return False;
    }
    return t.status == "Blocked" or bool(t.due_date and t.due_date < today);
}

impl order_attention(rows: list[Task]) {
    rows.sort(key=lambda (t: Task) { t.due_date or "9999-12-31" });
    rows.sort(key=lambda (t: Task) { 0 if t.status == "Blocked" else 1 });
}

impl column_rank(t: Task, rank: dict[str, int], kind_rank: dict[str, int]) -> int {
    if t.step_id in rank {
        return rank[t.step_id];
    }
    if t.status in rank {
        return rank[t.status];
    }
    kind = STATUS_KIND[t.status] if t.status in STATUS_KIND else "active";
    return kind_rank[kind] if kind in kind_rank else 0;
}

impl column_ranks(holder: Root) -> tuple[list[str], dict[str, int], dict[str, int]] {
    order = steps_of(holder);
    order.sort(key=lambda (s: WorkflowStep) { s.sort_order });
    order.sort(key=lambda (s: WorkflowStep) { s.x });
    keys: list[str] = [];
    rank: dict[str, int] = {};
    kind_rank: dict[str, int] = {};
    for (i, s) in enumerate(order) {
        keys.append(jid(s));
        rank[jid(s)] = i;
        if s.kind not in kind_rank {
            kind_rank[s.kind] = i;
        }
    }
    if len(order) == 0 {
        for (i, st) in enumerate(STATUSES) {
            keys.append(st);
            rank[st] = i;
            kind = STATUS_KIND[st] if st in STATUS_KIND else "active";
            if kind not in kind_rank {
                kind_rank[kind] = i;
            }
        }
    }
    return (keys, rank, kind_rank);
}

impl sort_tasks(holder: Root, rows: list[Task], field: str, reverse: bool) {
    rows.sort(key=lambda (t: Task) { jid(t); });
    if field == "step" {
        (keys, rank, kind_rank) = column_ranks(holder);
        rows.sort(key=lambda (t: Task) { t.sort_order });
        rows.sort(key=lambda (t: Task) { column_rank(t, rank, kind_rank); }, reverse=reverse);
    } elif field == "title" {
        rows.sort(key=lambda (t: Task) { t.title.lower(); }, reverse=reverse);
    } elif field == "priority" {
        rows.sort(
            key=lambda (t: Task) {
                PRIORITY_RANK[t.priority] if t.priority in PRIORITY_RANK else 1
            },
            reverse=reverse,
        );
    } elif field == "category" {
        rows.sort(key=lambda (t: Task) { t.category.lower(); }, reverse=reverse);
    } elif field == "estimate" {
        rows.sort(key=lambda (t: Task) { t.estimate }, reverse=reverse);
    } elif field == "due" {
        rows.sort(key=lambda (t: Task) { t.due_date or "9999-12-31" }, reverse=reverse);
    } elif field == "created" {
        rows.sort(key=lambda (t: Task) { t.created_at }, reverse=reverse);
    } else {
        rows.sort(key=lambda (t: Task) { t.updated_at }, reverse=reverse);
    }
}

impl ListTasks.start with Root entry {
    ensure_tallies(here);
    fresh = ensure_keys(here);
    if self.project_id {
        p = resolve(self.project_id);
        if not (isinstance(p, Project) and owned(here, p)) {
            report self.page_of(here, [], []);
        } elif fresh {
            report self.page_of(here, self.pool_of(here, [p]), [p]);
        } else {
            visit [p];
        }
    } else {
        cut = None if fresh else self.store_page(here, []);
        report cut or self.page_of(here, self.pool_of(here, []), []);
    }
}

impl ListTasks.gather with Project entry {
    cut = self.store_page(root, [here]);
    report cut or self.page_of(root, self.pool_of(root, [here]), [here]);
    disengage;
}

impl ListTasks.store_page(holder: Root, projects: list[Project]) -> TaskPage | None {
    if self.scope not in ["older", "done", "all"] or self.q.strip() or self.tag {
        return None;
    }
    (p, size, start, end) = page_bounds(self.page, self.page_size, 50, 500);
    cutoff = done_cutoff(self.done_days) if self.scope == "older" else FAR_FUTURE;
    whole = self.history_total(holder, [], cutoff);
    empty = TaskPage(rows=[], page=p, page_size=size, has_more=False, total=0, scope_total=whole);
    base = self.history_base(holder, projects, cutoff);
    if base is None or not cutoff {
        return empty;
    }
    columns: list[Column] = [];
    parts: list[list[QPred]] = [[]];
    if self.sort == "step" or self.column {
        columns = board_columns(holder);
    }
    if self.column {
        columns = [c for c in columns if c.key == self.column];
        if len(columns) == 0 {
            return empty;
        }
        parts = columns[0].parts;
    }
    rows: list[Task] = [];
    if self.sort == "step" {
        rows = column_window(base, columns, self.sort_dir == "desc", start, end);
    } else {
        (field, desc) = self.store_order();
        rows = sorted_window(base, parts, field, desc, start, end);
    }
    total = self.history_total(holder, projects, cutoff)
        if not self.narrowed()
        else parts_count(base, parts);
    return TaskPage(
        rows=hydrate_rows(holder, rows),
        page=p,
        page_size=size,
        has_more=total > end,
        total=total,
        scope_total=whole,
    );
}

impl ListTasks.history_base(holder: Root, projects: list[Project], cutoff: str) -> HistoryBase
    | None {
    preds: list[QPred] = [];
    if self.scope != "all" {
        preds.append(QPred(field="status", op="==", value="Done"));
    }
    if self.scope == "older" {
        preds.append(QPred(field="done_at", op="<", value=cutoff));
    }
    if self.category {
        preds.append(QPred(field="category", op="==", value=self.category));
    }
    if self.priority {
        preds.append(QPred(field="priority", op="==", value=self.priority));
    }
    if self.estimated == "yes" {
        preds.append(QPred(field="estimate", op=">", value=0.0));
    } elif self.estimated == "no" {
        preds.append(QPred(field="estimate", op="<=", value=0.0));
    }
    if self.assignee_id {
        m = resolve(self.assignee_id);
        if not isinstance(m, Member) or not owned(holder, m) {
            return None;
        }
        if projects {
            preds.append(QPred(field="project_id", op="==", value=jid(projects[0])));
        }
        return HistoryBase(origin=[m], via="member", preds=preds);
    }
    if projects {
        return HistoryBase(origin=[projects[0]], via="project", preds=preds);
    }
    boxes = [holder --> [?:Projects]];
    if not boxes {
        return None;
    }
    return HistoryBase(origin=[boxes[0]], via="box", preds=preds);
}

impl ListTasks.store_order -> tuple[str, bool] {
    if self.sort {
        field = SORT_FIELDS[self.sort] if self.sort in SORT_FIELDS else "updated_at";
        return (field, self.sort_dir == "desc");
    }
    if self.scope in ["older", "done"] {
        return ("updated_at", True);
    }
    return ("sort_order", False);
}

impl ListTasks.narrowed -> bool {
    return bool(
        self.category or self.priority or self.estimated or self.assignee_id or self.column
    );
}

impl ListTasks.history_total(holder: Root, projects: list[Project], cutoff: str) -> int {
    if projects {
        pr = projects[0];
        if self.scope == "all" {
            return pr.task_total;
        }
        return pr.done_total - project_done_since_count(pr, cutoff)
            if self.scope == "older"
            else pr.done_total;
    }
    totals = tally_totals(holder);
    if self.scope == "all" {
        return totals[0];
    }
    return totals[1] - done_since_count(holder, cutoff) if self.scope == "older" else totals[1];
}

impl ListTasks.pool_of(holder: Root, projects: list[Project]) -> list[Task] {
    cutoff = done_cutoff(self.done_days);
    cat = self.category;
    if projects {
        p = projects[0];
        if self.scope == "working" {
            return project_working(p, cutoff);
        } elif self.scope == "attention" {
            return project_open(p);
        } elif self.scope == "older" {
            return project_done_before_in(p, cutoff, cat)
                if cat
                else project_done_before(p, cutoff);
        } elif self.scope == "done" {
            return project_done_in(p, cat) if cat else project_done(p);
        }
        return project_tasks_in(p, cat) if cat else [p --> [?:Task]];
    }
    if self.scope == "working" {
        return working_tasks(holder, cutoff);
    } elif self.scope == "attention" {
        return open_tasks(holder);
    } elif self.scope == "older" {
        return done_before_in(holder, cutoff, cat) if cat else done_before(holder, cutoff);
    } elif self.scope == "done" {
        return done_tasks_in(holder, cat) if cat else done_tasks(holder);
    }
    return all_tasks_in(holder, cat) if cat else all_tasks(holder);
}

impl ListTasks.page_of(holder: Root, pool: list[Task], projects: list[Project]) -> TaskPage {
    (p, size, start, end) = page_bounds(self.page, self.page_size, 50, 500);
    needle = self.q.lower().strip();
    today = today_iso();
    cutoff = done_cutoff(self.done_days);
    filtered = bool(needle or self.tag or self.project_id or self.narrowed());
    (keys, rank, kind_rank) = column_ranks(holder) if self.column else ([], {}, {});
    picked: list[Task] = [];
    recent_done = 0;
    for t in pool {
        if needle and needle not in t.title.lower() {
            continue;
        }
        if self.category and t.category != self.category {
            continue;
        }
        if self.tag and self.tag not in t.tags {
            continue;
        }
        if self.estimated == "yes" and t.estimate <= 0.0 {
            continue;
        }
        if self.estimated == "no" and t.estimate > 0.0 {
            continue;
        }
        if self.priority and t.priority != self.priority {
            continue;
        }
        if self.column and keys[column_rank(t, rank, kind_rank)] != self.column {
            continue;
        }
        if self.scope == "attention" and not needs_attention(t, today) {
            continue;
        }
        if t.status == "Done" {
            recent_done = recent_done + 1;
        }
        picked.append(t);
    }
    if self.assignee_id {
        picked = self.assigned_to(holder, picked);
    }
    older = 0;
    if self.scope == "working" and cutoff and not filtered {
        older = tally_totals(holder)[1] - recent_done;
    }
    picked.sort(key=lambda (t: Task) { jid(t); });
    if self.sort {
        sort_tasks(holder, picked, self.sort, self.sort_dir == "desc");
    } elif needle {
        picked.sort(key=lambda (t: Task) { t.updated_at }, reverse=True);
        picked.sort(key=lambda (t: Task) { title_rank(t.title, needle); });
    } elif self.scope == "older" or self.scope == "done" {
        picked.sort(key=lambda (t: Task) { t.updated_at }, reverse=True);
    } elif self.scope == "attention" {
        order_attention(picked);
    } else {
        order_working(picked);
    }
    return TaskPage(
        rows=hydrate_rows(holder, picked[start:end]),
        page=p,
        page_size=size,
        has_more=len(picked) > end,
        total=len(picked),
        older=older,
        scope_total=self.scope_size(holder, pool, projects, cutoff, today),
    );
}

impl ListTasks.scope_size(
    holder: Root, pool: list[Task], projects: list[Project], cutoff: str, today: str
) -> int {
    whole = pool;
    if projects or self.category {
        if self.scope == "done" {
            return tally_totals(holder)[1];
        } elif self.scope == "all" {
            return tally_totals(holder)[0];
        } elif self.scope == "older" {
            return tally_totals(holder)[1] - done_since_count(holder, cutoff) if cutoff else 0;
        }
        whole = working_tasks(holder, cutoff) if self.scope == "working" else open_tasks(holder);
    }
    if self.scope != "attention" {
        return len(whole);
    }
    n = 0;
    for t in whole {
        if needs_attention(t, today) {
            n = n + 1;
        }
    }
    return n;
}

impl ListTasks.assigned_to(holder: Root, found: list[Task]) -> list[Task] {
    m = resolve(self.assignee_id);
    if not isinstance(m, Member) or not owned(holder, m) {
        return [];
    }
    return [t for t in found if self.assignee_id in t.assignee_ids];
}

impl week_of(monday: str) -> str {
    anchor = monday if len(monday) >= 10 else today_iso();
    return week_start(anchor) or anchor;
}

impl task_totals(
    holder: Root, open: list[Task], week_done: list[Task], names: TaskNames, monday: str
) -> TaskTotals {
    week0 = week_of(monday);
    today = today_iso();
    starts = [shift_day(week0, -7 * (3 - i)) for i in range(4)];
    by_week = [0, 0, 0, 0];
    open_count = 0;
    overdue_count = 0;
    blocked_count = 0;
    blocked_by_project: dict[str, int] = {};
    active_by_project: dict[str, int] = {};
    open_by_member: dict[str, int] = {};
    done_by_member: dict[str, int] = {};
    days = [shift_day(week0, i) for i in range(7)];
    by_day = [0, 0, 0, 0, 0, 0, 0];
    for t in open {
        open_count = open_count + 1;
        if t.status == "Blocked" {
            blocked_count = blocked_count + 1;
            blocked_by_project[t.project_id] = (
                blocked_by_project[t.project_id] if t.project_id in blocked_by_project else 0
            )
                + 1;
        } elif t.status in ACTIVE_STATUSES {
            active_by_project[t.project_id] = (
                active_by_project[t.project_id] if t.project_id in active_by_project else 0
            )
                + 1;
        }
        if t.due_date and t.due_date < today {
            overdue_count = overdue_count + 1;
        }
        for who in names.ids_of(t) {
            open_by_member[who] = (open_by_member[who] if who in open_by_member else 0) + 1;
        }
    }
    for t in week_done {
        if not moved_to_done(t) or done_day(t) < week0 {
            continue;
        }
        if done_day(t) in days {
            at = days.index(done_day(t));
            by_day[at] = by_day[at] + 1;
        }
        for who in names.ids_of(t) {
            done_by_member[who] = (done_by_member[who] if who in done_by_member else 0) + 1;
        }
    }
    tallies: list[ProjectTally] = [];
    for pr in projects_of(holder) {
        pid = jid(pr);
        for (i, week) in enumerate(starts) {
            if week in pr.week_finished {
                by_week[i] = by_week[i] + pr.week_finished[week];
            }
        }
        tallies.append(
            ProjectTally(
                project_id=pid,
                total=pr.task_total,
                done=pr.done_total,
                blocked=blocked_by_project[pid] if pid in blocked_by_project else 0,
                active=active_by_project[pid] if pid in active_by_project else 0,
            ),
        );
    }
    people: list[MemberTally] = [];
    for m in members_of(holder) {
        mid = jid(m);
        people.append(
            MemberTally(
                member_id=mid,
                open=open_by_member[mid] if mid in open_by_member else 0,
                done_in_week=done_by_member[mid] if mid in done_by_member else 0,
            ),
        );
    }
    return TaskTotals(
        open=open_count,
        overdue=overdue_count,
        blocked=blocked_count,
        done_by_week=by_week,
        done_by_day=by_day,
        projects=tallies,
        members=people,
        categories=categories_of(holder),
    );
}

impl TaskCounts.count with Root entry {
    ensure_tallies(here);
    ensure_history(here);
    report task_totals(
        here,
        open_tasks(here),
        done_since(here, week_of(self.monday)),
        task_names(here),
        self.monday,
    );
}

impl TaskHistory.start with Root entry {
    ensure_tallies(here);
    ensure_history(here);
    if self.project_id {
        p = resolve(self.project_id);
        if isinstance(p, Project) and owned(here, p) {
            visit [p];
        } else {
            report self.history_of([], [0, 0, 0]);
        }
    } else {
        report self.history_of(projects_of(here), tally_totals(here));
    }
}

impl TaskHistory.gather with Project entry {
    report self.history_of([here], [here.task_total, here.done_total, here.seeded_done_total]);
    disengage;
}

impl TaskHistory.starts -> list[str] {
    count = min(max(self.weeks, 4), 52);
    week0 = week_of(self.monday);
    return [shift_day(week0, -7 * (count - 1 - i)) for i in range(count)];
}

impl TaskHistory.history_of(projects: list[Project], totals: list[int]) -> WeeklyHistory {
    starts = self.starts();
    count = len(starts);
    added = [0 for _ in range(count)];
    finished = [0 for _ in range(count)];
    for p in projects {
        for (i, week) in enumerate(starts) {
            if week in p.week_added {
                added[i] = added[i] + p.week_added[week];
            }
            if week in p.week_finished {
                finished[i] = finished[i] + p.week_finished[week];
            }
        }
    }
    scope_before = totals[0] - totals[2] - sum(added);
    done_before = totals[1] - totals[2] - sum(finished);
    scope: list[int] = [];
    done: list[int] = [];
    for i in range(count) {
        scope_before = scope_before + added[i];
        done_before = done_before + finished[i];
        scope.append(scope_before);
        done.append(done_before);
    }
    return WeeklyHistory(weeks=starts, added=added, finished=finished, scope=scope, done=done);
}

impl CreateTask.start with Root entry {
    if not self.title.strip() {
        disengage;
    }
    p = resolve(self.project_id);
    if isinstance(p, Project) and owned(here, p) and p.active {
        visit [p];
    }
}

impl CreateTask.create with Project entry {
    holder = root;
    col = self.status if self.status in STATUSES else "Backlog";
    step = "";
    if self.step_id {
        mapped = status_for_step(holder, self.step_id);
        if mapped {
            col = mapped;
            step = self.step_id;
        }
    }
    chosen = resolve(step) if step else None;
    if isinstance(chosen, WorkflowStep) and chosen.refusal(self.due_date, "") {
        disengage;
    }
    top = (step_column_peak(holder, step) if step else status_column_peak(holder, col));
    peak = top[0].sort_order if top else 0.0;
    stamp = now_iso();
    fresh = here ++> Task(
        title=self.title.strip(),
        category=self.category,
        tags=clean_tags(self.tags),
        estimate=self.estimate,
        priority=self.priority,
        status=col,
        step_id=step,
        due_date=self.due_date,
        start_date=iso_day(self.start_date),
        notes=self.notes,
        issue_link=self.issue_link,
        created_at=stamp,
        updated_at=stamp,
        done_at=stamp if col == "Done" else "",
        sort_order=peak + 1024.0,
        project_id=jid(here),
    );
    on_attached(holder, fresh);
    fresh.keep_keys();
    fresh.assignee_ids = link_assignees(holder, fresh, self.assignee_ids);
    count_task(here, fresh, 1);
    note_category(holder, fresh.category);
    record_task_event(
        holder,
        fresh,
        "Added to " + (chosen.name if isinstance(chosen, WorkflowStep) else col),
        stamp,
    );
    report fresh.to_view();
    disengage;
}

impl link_assignees(holder: Root, t: Task, wanted: list[str]) -> list[str] {
    for e in [edge t ->:AssignedTo:->] {
        del e;
    }
    linked: list[str] = [];
    for aid in wanted {
        m = resolve(aid);
        if isinstance(m, Member) and owned(holder, m) and aid not in linked {
            t +>:AssignedTo():+> m;
            linked.append(aid);
        }
    }
    return linked;
}

impl find_task.locate with Root entry {
    target = resolve(self.task_id);
    if isinstance(target, Task) and owned(here, target) {
        visit [target];
    }
}

impl UpdateTask.apply with Task entry {
    holder = root;
    landing = self.status;
    refused = "";
    was_step = here.step_id;
    if self.step_id {
        mapped = status_for_step(holder, self.step_id);
        target = resolve(self.step_id);
        if mapped and self.step_id != here.step_id and isinstance(target, WorkflowStep) {
            refused = target.refusal(self.due_date, self.pr_link.strip());
        }
        if refused {
            landing = here.status;
        } elif mapped {
            landing = mapped;
            here.step_id = self.step_id;
        }
    }
    was = here.status;
    moved = (landing and landing != was) or here.step_id != was_step;
    here.title = self.title;
    was_category = here.category;
    here.category = self.category;
    if self.category != was_category {
        note_category(holder, self.category);
        forget_category(holder, was_category, jid(here));
    }
    here.tags = clean_tags(self.tags);
    here.estimate = self.estimate;
    here.priority = self.priority;
    here.set_status(landing, now_iso());
    here.due_date = self.due_date;
    here.keep_keys();
    here.start_date = iso_day(self.start_date);
    here.notes = self.notes;
    here.issue_link = self.issue_link;
    here.pr_link = self.pr_link;
    here.review_due = self.review_due;
    rev = resolve(self.reviewer_id);
    if isinstance(rev, Member) and owned(holder, rev) {
        here.reviewer_id = self.reviewer_id;
        here.reviewer_name = rev.full_name();
    } else {
        here.reviewer_id = "";
        here.reviewer_name = "";
    }
    here.updated_at = now_iso();
    here.assignee_ids = link_assignees(holder, here, self.assignee_ids);
    p = resolve(self.project_id);
    if isinstance(p, Project) and owned(holder, p) {
        current = [here <-- [?:Project]];
        if not current or jid(current[0]) != jid(p) {
            rehome_task(here, p);
        }
    }
    if moved {
        now_on = resolve(here.step_id) if here.step_id else None;
        line = "Moved to " + (now_on.name if isinstance(now_on, WorkflowStep) else here.status);
        if here.status == "Done" or was == "Done" {
            wrote = sync_issue_state(holder, here, here.status == "Done", here.updated_at);
            if wrote {
                line = line + " · " + wrote;
            }
        }
        labelled = sync_step_labels(holder, here, was_step, here.step_id, "");
        if labelled {
            line = line + " · " + labelled;
        }
        record_task_event(holder, here, line, here.updated_at);
    }
    view = here.to_view();
    view.refused = refused;
    report view;
    disengage;
}

impl GetTask.deliver with Task entry {
    report here.to_view();
    disengage;
}

impl ListTaskTitles.gather with Root entry {
    ensure_tallies(here);
    (p, size, start, end) = page_bounds(1, self.limit, 500, 500);
    picked = working_tasks(here, done_cutoff(self.done_days));
    picked.sort(key=lambda (t: Task) { jid(t); });
    order_working(picked);
    report [TaskTitle(id=jid(t), title=t.title) for t in picked[:size]];
}

impl checklist_rows(t: Task) -> list[dict[str, any]] {
    rows: list[dict[str, any]] = [];
    for item in t.checklist {
        if isinstance(item, dict) and item.get("id") and item.get("text") {
            rows.append({
                "id": str(item["id"]),
                "text": str(item["text"]),
                "done": bool(item.get("done")),
            });
        }
    }
    return rows;
}

impl AddChecklistItem.add with Task entry {
    text = self.text.strip()[:CHECKLIST_TEXT_MAX];
    rows = checklist_rows(here);
    if text and len(rows) < CHECKLIST_MAX {
        rows.append({"id": short_id(), "text": text, "done": False});
        here.checklist = rows;
        here.updated_at = now_iso();
    }
    report here.to_view();
    disengage;
}

impl SetChecklistItem.put with Task entry {
    rows = checklist_rows(here);
    checked = "";
    changed = False;
    for item in rows {
        if item["id"] != self.item_id {
            continue;
        }
        fresh = self.text.strip()[:CHECKLIST_TEXT_MAX];
        if fresh and fresh != item["text"] {
            item["text"] = fresh;
            changed = True;
        }
        if self.done == "yes" and not item["done"] {
            item["done"] = True;
            checked = str(item["text"]);
            changed = True;
        } elif self.done == "no" and item["done"] {
            item["done"] = False;
            changed = True;
        }
    }
    if changed {
        here.checklist = rows;
        here.updated_at = now_iso();
        if checked {
            ticked = 0;
            for item in rows {
                if item["done"] {
                    ticked = ticked + 1;
                }
            }
            record_task_event(
                root,
                here,
                "Checked off: " + checked + " (" + str(ticked) + "/" + str(len(rows)) + ")",
                here.updated_at,
            );
        }
    }
    report here.to_view();
    disengage;
}

impl RemoveChecklistItem.remove with Task entry {
    rows = checklist_rows(here);
    kept = [item for item in rows if item["id"] != self.item_id];
    if len(kept) != len(rows) {
        here.checklist = kept;
        here.updated_at = now_iso();
    }
    report here.to_view();
    disengage;
}

impl SetMoveInfo.apply with Task entry {
    holder = root;
    rev = resolve(self.reviewer_id);
    if isinstance(rev, Member) and owned(holder, rev) {
        here.reviewer_id = self.reviewer_id;
        here.reviewer_name = rev.full_name();
    }
    if self.review_due {
        here.review_due = self.review_due;
    }
    if self.pr_link.strip() {
        here.pr_link = self.pr_link.strip();
    }
    if self.note.strip() {
        line = "**" + now_iso()[:10] + ":** " + self.note.strip();
        if not here.notes.startswith(line) {
            here.notes = line + ("\n\n" + here.notes if here.notes else "");
        }
    }
    here.updated_at = now_iso();
    sync_task_links(holder, here, self.note.strip());
    report here.to_view();
    disengage;
}

impl MoveTask.move with Task entry {
    holder = root;
    landing = self.status;
    label = self.status;
    positioned = bool(self.before_id or self.after_id);
    was_step = here.step_id;
    reorder = False;
    handed: list[Member] = [];
    if self.step_id {
        mapped = status_for_step(holder, self.step_id);
        if not mapped {
            disengage;
        }
        landing = mapped;
        reorder = positioned and self.step_id == here.step_id;
        if self.step_id != here.step_id {
            step = resolve(self.step_id);
            if isinstance(step, WorkflowStep) {
                refused = step.refusal(here.due_date, here.pr_link);
                if refused {
                    view = here.to_view();
                    view.refused = refused;
                    report view;
                    disengage;
                }
                handed = handoff_target(holder, here, step);
            }
        }
        here.step_id = self.step_id;
        landed = resolve(self.step_id);
        label = landed.name if isinstance(landed, WorkflowStep) else mapped;
    } else {
        reorder = positioned and not here.step_id and landing == here.status;
        here.step_id = "";
    }
    was = here.status;
    here.set_status(landing, now_iso());
    here.sort_order = self.landing_sort(holder, here, landing);
    if not reorder {
        here.updated_at = now_iso();
    }
    tail = landing_tail(holder, here, handed, was, was_step, "");
    if landing != was or tail or here.step_id != was_step {
        record_task_event(holder, here, "Moved to " + label + tail, here.updated_at);
    }
    report here.to_view();
    disengage;
}

impl MoveTask.landing_sort(holder: Root, moving: Task, landing: str) -> float {
    anchor_id = self.before_id or self.after_id;
    anchor = resolve(anchor_id) if anchor_id else None;
    if isinstance(anchor, Task)
        and jid(anchor) != jid(moving)
        and owned(holder, anchor)
        and self.in_column(anchor, landing)
    {
        ahead = bool(self.before_id);
        if ahead {
            hi = anchor.sort_order;
            below = self.others(self.column_below(holder, landing, hi), moving);
            lo = below[0].sort_order if below else hi - 2048.0;
        } else {
            lo = anchor.sort_order;
            above = self.others(self.column_above(holder, landing, lo), moving);
            hi = above[0].sort_order if above else lo + 2048.0;
        }
        mid = (lo + hi) / 2.0;
        if mid > lo and mid < hi {
            return mid;
        }
        col = self.others(self.column_all(holder, landing), moving);
        col.sort(key=lambda (t: Task) { jid(t); });
        col.sort(key=lambda (t: Task) { t.sort_order });
        slot = len(col);
        for (i, t) in enumerate(col) {
            if jid(t) == jid(anchor) {
                slot = i;
            }
        }
        at = slot if ahead else slot + 1;
        spread = col[0:at] + [moving] + col[at:];
        n = 0.0;
        out = 0.0;
        for t in spread {
            n = n + 1024.0;
            t.sort_order = n;
            if jid(t) == jid(moving) {
                out = n;
            }
        }
        return out;
    }
    top = self.others(self.column_peak(holder, landing), moving);
    peak = top[0].sort_order if top else 0.0;
    return peak + 1024.0;
}

impl MoveTask.in_column(t: Task, landing: str) -> bool {
    if self.step_id {
        return t.step_id == self.step_id;
    }
    return t.status == landing and not t.step_id;
}

impl MoveTask.column_peak(holder: Root, landing: str) -> list[Task] {
    if self.step_id {
        return step_column_peak(holder, self.step_id);
    }
    return status_column_peak(holder, landing);
}

impl MoveTask.column_below(holder: Root, landing: str, bound: float) -> list[Task] {
    if self.step_id {
        return step_column_below(holder, self.step_id, bound);
    }
    return status_column_below(holder, landing, bound);
}

impl MoveTask.column_above(holder: Root, landing: str, bound: float) -> list[Task] {
    if self.step_id {
        return step_column_above(holder, self.step_id, bound);
    }
    return status_column_above(holder, landing, bound);
}

impl MoveTask.column_all(holder: Root, landing: str) -> list[Task] {
    if self.step_id {
        return step_column(holder, self.step_id);
    }
    return status_column(holder, landing);
}

impl MoveTask.others(rows: list[Task], moving: Task) -> list[Task] {
    return [t for t in rows if jid(t) != jid(moving)];
}

impl DeleteTask.remove with Task entry {
    gone = jid(here);
    for p in task_project(here) {
        count_task(p, here, -1);
    }
    forget_category(root, here.category, gone);
    doomed = here;
    del doomed;
    report {"deleted": gone};
    disengage;
}
