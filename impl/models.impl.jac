impl resolve(anchor_id: str) -> any {
    if not anchor_id {
        return None;
    }
    try {
        return jobj(anchor_id);
    } except Exception {
        return None;
    }
}

impl on_attached(holder: any, fresh: any) {
    return;
}

impl valid_full_name(full_name: str) -> bool {
    if full_name.count("/") != 1 {
        return False;
    }
    for part in full_name.split("/") {
        if not part or len(part) > 100 {
            return False;
        }
        for ch in part {
            if not (ch.isalnum() or ch in "-_.") {
                return False;
            }
        }
    }
    return True;
}

impl is_container(owner: any) -> bool {
    return (
        isinstance(owner, Projects)
        or isinstance(owner, Project)
        or isinstance(owner, Members)
        or isinstance(owner, Roles)
        or isinstance(owner, WorkflowSteps)
        or isinstance(owner, Logs)
        or isinstance(owner, LogDay)
        or isinstance(owner, FilterSets)
        or isinstance(owner, Role)
        or isinstance(owner, AgentRuns)
        or isinstance(owner, Agents)
        or isinstance(owner, AiProviders)
    );
}

impl owned(holder: any, target: any) -> bool {
    frontier: list[any] = [target];
    for hop in range(3) {
        higher: list[any] = [];
        for node_ in frontier {
            for owner in [node_ <--] {
                if jid(owner) == jid(holder) {
                    return True;
                }
                if is_container(owner) {
                    higher.append(owner);
                }
            }
        }
        frontier = higher;
    }
    return False;
}

impl Member.full_name -> str {
    return (self.first_name + " " + self.last_name).strip();
}

impl Task.keep_keys {
    self.row_key = jid(self);
    self.title_key = sort_text(self.title);
    self.category_key = sort_text(self.category);
    self.priority_rank = {"High": 0, "Medium": 1, "Low": 2}.get(self.priority, 1);
    self.due_key = self.due_date or "9999-12-31";
}

impl Task.set_status(status: str, stamp: str) {
    was_done = self.status == "Done";
    was_seeded = seeded_done(self);
    before = history_days(self);
    if status == "Done" and not was_done {
        self.done_at = stamp;
    } elif status != "Done" {
        self.done_at = "";
    }
    self.status = status;
    now_done = status == "Done";
    now_seeded = seeded_done(self);
    if was_done == now_done and was_seeded == now_seeded {
        return;
    }
    for p in task_project(self) {
        if was_done != now_done {
            p.done_total = p.done_total + (1 if now_done else -1);
        }
        if was_seeded != now_seeded {
            p.seeded_done_total = p.seeded_done_total + (1 if now_seeded else -1);
        }
        shift_history(p, before, history_days(self));
    }
}

impl Task.to_view -> TaskView {
    assignee_ids: list[str] = [];
    assignee_names: list[str] = [];
    for a in [self ->:AssignedTo:->] {
        assignee_ids.append(jid(a));
        assignee_names.append(a.full_name());
    }
    project_id = "";
    project_name = "";
    projects = [self <-- [?:Project]];
    if projects {
        project_id = jid(projects[0]);
        project_name = projects[0].name;
    }
    return self.view_with(assignee_ids, assignee_names, project_id, project_name);
}

impl Task.row_with(
    assignee_ids: list[str], assignee_names: list[str], project_id: str, project_name: str
) -> TaskRow {
    counts = checklist_counts(self.checklist);
    return TaskRow(
        id=jid(self),
        title=self.title,
        category=self.category,
        tags=self.tags,
        estimate=self.estimate,
        priority=self.priority,
        status=self.status,
        step_id=self.step_id,
        due_date=self.due_date,
        created_at=self.created_at,
        updated_at=self.updated_at,
        done_at=self.done_at,
        sort_order=self.sort_order,
        assignee_ids=assignee_ids,
        assignee_names=assignee_names,
        issue_link=self.issue_link,
        pr_link=self.pr_link,
        reviewer_id=self.reviewer_id,
        reviewer_name=self.reviewer_name,
        review_due=self.review_due,
        project_id=project_id,
        project_name=project_name,
        gh_repo=self.gh_repo,
        gh_issue_number=self.gh_issue_number,
        gh_issue_state=self.gh_issue_state,
        gh_parent_repo=self.gh_parent_repo,
        gh_parent_number=self.gh_parent_number,
        gh_sub_total=self.gh_sub_total,
        gh_sub_done=self.gh_sub_done,
        pr_number=self.pr_number,
        pr_state=self.pr_state,
        start_date=self.start_date,
        note_lead=note_lead(self.notes),
        checklist_done=counts[0],
        checklist_total=counts[1],
        ai_state=self.ai_state,
        ai_outcome=self.ai_outcome,
        ai_comments=self.ai_comments,
        ai_blocking=self.ai_blocking,
    );
}

impl Task.view_with(
    assignee_ids: list[str], assignee_names: list[str], project_id: str, project_name: str
) -> TaskView {
    row = self.row_with(assignee_ids, assignee_names, project_id, project_name);
    return TaskView(
        **vars(row),
        notes=self.notes,
        gh_synced_at=self.gh_synced_at,
        gh_assignees=self.gh_assignees,
        pr_review_state=self.pr_review_state,
        checklist=self.checklist,
    );
}

impl note_lead(notes: str) -> str {
    text = notes.strip() if notes else "";
    if not text {
        return "";
    }
    return text.split("\n")[0].strip()[:NOTE_LEAD_MAX];
}

impl checklist_counts(items: list[dict[str, any]]) -> list[int] {
    done = 0;
    for item in items {
        if isinstance(item, dict) and item.get("done") {
            done = done + 1;
        }
    }
    return [done, len(items)];
}

impl WorkflowStep.refusal(due_date: str, pr_link: str) -> str {
    if self.needs_due_date and not due_date {
        return self.name + " needs a due date";
    }
    if self.needs_pr and not pr_link {
        return self.name + " needs a linked PR";
    }
    return "";
}

impl filter_set_view(s: FilterSet) -> FilterSetView {
    return FilterSetView(id=jid(s), name=s.name, page=s.page, filters=dict(s.filters));
}

impl agent_reviews(a: Agent) -> bool {
    return "read_pr" in a.tools and "comment_on_pr" in a.tools;
}

impl agent_view(a: Agent) -> AgentView {
    return AgentView(
        id=jid(a),
        name=a.name,
        role_id=a.role_id,
        projects=list(a.projects),
        steps=list(a.steps),
        event=a.event,
        tools=list(a.tools),
        access=dict(a.access),
        mode=a.mode,
        duties=list(a.duties),
        prompt=a.prompt,
        rules=a.rules,
        model=a.model,
        enabled=a.enabled,
        runs=agent_reviews(a),
        canvas=dict(a.canvas),
        updated_at=a.updated_at,
    );
}

impl responsibility_view(r: Responsibility, role_id: str = "") -> ResponsibilityView {
    owner = role_id;
    if not owner {
        owners = [r <-- [?:Role]];
        owner = jid(owners[0]) if owners else "";
    }
    return ResponsibilityView(
        id=jid(r),
        role_id=owner,
        key=r.key,
        enabled=r.enabled,
        on_steps=list(r.on_steps),
        instructions=r.instructions,
        mode=r.mode,
        model=r.model,
        updated_at=r.updated_at,
    );
}

impl agent_run_view(r: AgentRun) -> AgentRunView {
    return AgentRunView(
        id=jid(r),
        task_id=r.task_id,
        responsibility_id=r.responsibility_id,
        key=r.key,
        status=r.status,
        pr_repo=r.pr_repo,
        pr_number=r.pr_number,
        head_sha=r.head_sha,
        verdict=r.verdict,
        comments=r.comments,
        blocking=r.blocking,
        summary=r.summary,
        review_url=r.review_url,
        error=r.error,
        model=r.model,
        tokens_in=r.tokens_in,
        tokens_out=r.tokens_out,
        cost_usd=r.cost_usd,
        attempts=r.attempts,
        next_try_at=r.next_try_at,
        queued_at=r.queued_at,
        started_at=r.started_at,
        finished_at=r.finished_at,
    );
}

impl role_view(r: Role) -> RoleView {
    return RoleView(id=jid(r), name=r.name, blurb=r.blurb, color=r.color, sort_order=r.sort_order);
}

impl repo_view(r: Repo) -> RepoView {
    project_id = "";
    project_name = "";
    for p in [r <-:HasRepo:<-] {
        project_id = jid(p);
        project_name = p.name;
    }
    return RepoView(
        id=jid(r),
        full_name=r.full_name,
        project_id=project_id,
        project_name=project_name,
        auto_sync=r.auto_sync,
        auto_done=r.auto_done,
        auto_close=r.auto_close,
        label_sync=r.label_sync,
    );
}

impl projects_of(holder: Root) -> list[Project] {
    out: list[Project] = [];
    for box in [holder --> [?:Projects]] {
        out.extend([box --> [?:Project]]);
    }
    return out;
}

impl default_project(holder: Root) -> Project | None {
    live = [p for p in projects_of(holder) if p.active];
    live.sort(key=lambda (p: Project) { jid(p); });
    live.sort(key=lambda (p: Project) { p.name.lower(); });
    live.sort(key=lambda (p: Project) { p.created_at });
    return live[0] if live else None;
}

impl members_of(holder: Root) -> list[Member] {
    out: list[Member] = [];
    for box in [holder --> [?:Members]] {
        out.extend([box --> [?:Member]]);
    }
    return out;
}

impl roles_of(holder: Root) -> list[Role] {
    out: list[Role] = [];
    for box in [holder --> [?:Roles]] {
        out.extend([box --> [?:Role]]);
    }
    return out;
}

impl filter_sets_of(holder: Root) -> list[FilterSet] {
    out: list[FilterSet] = [];
    for box in [holder --> [?:FilterSets]] {
        out.extend([box --> [?:FilterSet]]);
    }
    return out;
}

impl page_filter_sets(holder: Root, which: str) -> list[FilterSet] {
    out: list[FilterSet] = [];
    for box in [holder --> [?:FilterSets]] {
        out.extend([box --> [?:FilterSet, page == which]]);
    }
    return out;
}

impl steps_of(holder: Root) -> list[WorkflowStep] {
    out: list[WorkflowStep] = [];
    for box in [holder --> [?:WorkflowSteps]] {
        out.extend([box --> [?:WorkflowStep]]);
    }
    return out;
}

impl responsibilities_on_step(holder: Root, step: WorkflowStep) -> list[Responsibility] {
    role = step.owner.strip() if step.owner else "";
    out: list[Responsibility] = [];
    if not role or role == "anyone" {
        return out;
    }
    for box in [holder --> [?:Roles]] {
        for r in [box --> [?:Role, name == role] --> [?:Responsibility]] {
            if r.enabled and (not r.on_steps or jid(step) in r.on_steps) {
                out.append(r);
            }
        }
    }
    return out;
}

impl agents_on_step(holder: Root, step: WorkflowStep, project_id: str) -> list[Agent] {
    out: list[Agent] = [];
    for box in [holder --> [?:Agents]] {
        for a in [box --> [?:Agent]] {
            if a.enabled
                and agent_reviews(a)
                and jid(step) in a.steps
                and (not a.projects or not project_id or project_id in a.projects)
            {
                out.append(a);
            }
        }
    }
    return out;
}

impl runs_of_task(holder: Root, tid: str) -> list[AgentRun] {
    out: list[AgentRun] = [];
    for box in [holder --> [?:AgentRuns]] {
        out.extend([box --> [?:AgentRun, task_id == tid]]);
    }
    out.sort(key=lambda (r: AgentRun) { jid(r); }, reverse=True);
    out.sort(key=lambda (r: AgentRun) { r.queued_at }, reverse=True);
    return out;
}

impl run_by_key(holder: Root, said: str) -> list[AgentRun] {
    out: list[AgentRun] = [];
    for box in [holder --> [?:AgentRuns]] {
        out.extend([box --> [?:AgentRun, run_key == said]]);
    }
    return out;
}

impl active_run(holder: Root, tid: str, rid: str) -> list[AgentRun] {
    out: list[AgentRun] = [];
    for box in [holder --> [?:AgentRuns]] {
        for r in [box --> [?:AgentRun, task_id == tid, responsibility_id == rid]] {
            if r.status == "queued" or r.status == "running" {
                out.append(r);
            }
        }
    }
    return out;
}

impl settle_ai(holder: Root, t: Task, now: dict[str, str], stamp: str) {
    seen: list[str] = [];
    for r in runs_of_task(holder, jid(t)) {
        if jid(r) not in now {
            seen.append(r.status);
        }
    }
    seen.extend(list(now.values()));
    if t.ai_queued_at == stamp {
        seen.append("queued");
    }
    t.ai_state = "running" if "running" in seen else ("queued" if "queued" in seen else "");
}

impl note_ai_outcome(t: Task, run: AgentRun) {
    t.ai_outcome = "";
    if run.status == "failed" {
        t.ai_outcome = "failed";
    } elif run.status == "done" {
        t.ai_outcome = "changes" if run.verdict == "request_changes" else "reviewed";
        t.ai_comments = run.comments;
        t.ai_blocking = run.blocking;
    }
}

impl open_run_count(holder: Root) -> int {
    total = 0;
    for box in [holder --> [?:AgentRuns]] {
        total = total + len([box --> [?:AgentRun, status == "running"]]);
        total = total + len([box --> [?:AgentRun, status == "queued"]]);
    }
    return total;
}

impl ai_enabled(holder: Root) -> bool {
    for box in [holder --> [?:AgentRuns]] {
        if box.enabled {
            return True;
        }
    }
    return False;
}

impl agent_run_key(task_id: str, responsibility_id: str, head_sha: str) -> str {
    return task_id + ":" + responsibility_id + ":" + head_sha;
}

impl days_between(holder: Root, since: str, until: str) -> list[LogDay] {
    out: list[LogDay] = [];
    for box in [holder --> [?:Logs]] {
        out.extend([box --> [?:LogDay, date >= since, date <= until]]);
    }
    return out;
}

impl day_entries(day: LogDay, start: int, stop: int) -> list[LogEntry] {
    return [day --> [?:LogEntry, -sort_key]][start:stop];
}

impl day_task_entries(day: LogDay, tid: str) -> list[LogEntry] {
    return [day --> [?:LogEntry, task_id == tid]];
}

impl day_import_lines(day: LogDay, full_name: str) -> list[LogEntry] {
    return [day --> [?:LogEntry, repo == full_name, task_id == ""]];
}

impl task_entries_between(holder: Root, tid: str, since: str, until: str) -> list[LogEntry] {
    out: list[LogEntry] = [];
    for box in [holder --> [?:Logs]] {
        out.extend(
            [box --> [?:LogDay, date >= since, date <= until] --> [?:LogEntry, task_id == tid]]
        );
    }
    return out;
}

impl blocked_lines(holder: Root, tid: str, since: str, until: str) -> list[LogEntry] {
    out: list[LogEntry] = [];
    for box in [holder --> [?:Logs]] {
        out.extend(
            [box --> [?:LogDay, date >= since, date <= until] --> [?:LogEntry, task_id
                == tid, status == "Blocked"]],
        );
    }
    return out;
}

impl entry_key(at: str, date: str, id: str) -> str {
    base = at or date;
    digits = "".join([c for c in base[:19] if c.isdigit()]);
    frac = "";
    if len(base) > 20 and base[19] == "." {
        for c in base[20:] {
            if not c.isdigit() {
                break;
            }
            frac = frac + c;
        }
    }
    return (digits + "00000000000000")[:14] + (frac + "000000")[:6] + id;
}

impl entry_people(member_name: str) -> list[str] {
    out: list[str] = [];
    for who in member_name.split(",") {
        name = who.strip();
        if name {
            out.append(name);
        }
    }
    return out;
}

impl tally_entry(day: LogDay, row: LogEntry, delta: int) {
    if not day.tallied {
        return;
    }
    day.entry_total = max(0, day.entry_total + delta);
    counts = dict(day.member_counts);
    for name in entry_people(row.member_name) {
        left = (counts[name] if name in counts else 0) + delta;
        if left > 0 {
            counts[name] = left;
        } elif name in counts {
            del counts[name];
        }
    }
    day.member_counts = counts;
}

impl note_entry(day: LogDay, row: LogEntry) {
    row.sort_key = entry_key(row.at, row.date, jid(row));
    tally_entry(day, row, 1);
}

impl forget_entry(row: LogEntry) {
    for day in [row <-- [?:LogDay]] {
        tally_entry(day, row, -1);
    }
}

impl all_tasks(holder: Root) -> list[Task] {
    out: list[Task] = [];
    for p in projects_of(holder) {
        out.extend([p --> [?:Task]]);
    }
    return out;
}

impl all_tasks_in(holder: Root, said: str) -> list[Task] {
    out: list[Task] = [];
    for p in projects_of(holder) {
        out.extend([p --> [?:Task, category == said]]);
    }
    return out;
}

impl open_tasks(holder: Root) -> list[Task] {
    out: list[Task] = [];
    for box in [holder --> [?:Projects]] {
        out.extend([box --> [?:Project] --> [?:Task, status != "Done"]]);
    }
    return out;
}

impl done_since(holder: Root, since: str) -> list[Task] {
    out: list[Task] = [];
    for box in [holder --> [?:Projects]] {
        out.extend([box --> [?:Project] --> [?:Task, status == "Done", done_at >= since]]);
    }
    return out;
}

impl done_before(holder: Root, cutoff: str) -> list[Task] {
    out: list[Task] = [];
    if not cutoff {
        return out;
    }
    for box in [holder --> [?:Projects]] {
        out.extend([box --> [?:Project] --> [?:Task, status == "Done", done_at < cutoff]]);
    }
    return out;
}

impl done_before_in(holder: Root, cutoff: str, said: str) -> list[Task] {
    out: list[Task] = [];
    if not cutoff {
        return out;
    }
    for box in [holder --> [?:Projects]] {
        out.extend(
            [box --> [?:Project] --> [?:Task, status == "Done", done_at < cutoff, category == said]]
        );
    }
    return out;
}

impl done_tasks(holder: Root) -> list[Task] {
    out: list[Task] = [];
    for box in [holder --> [?:Projects]] {
        out.extend([box --> [?:Project] --> [?:Task, status == "Done"]]);
    }
    return out;
}

impl done_tasks_in(holder: Root, said: str) -> list[Task] {
    out: list[Task] = [];
    for box in [holder --> [?:Projects]] {
        out.extend([box --> [?:Project] --> [?:Task, status == "Done", category == said]]);
    }
    return out;
}

impl working_tasks(holder: Root, cutoff: str) -> list[Task] {
    out = open_tasks(holder);
    out.extend(done_since(holder, cutoff) if cutoff else done_tasks(holder));
    return out;
}

impl project_tasks_in(p: Project, said: str) -> list[Task] {
    return [p --> [?:Task, category == said]];
}

impl project_open(p: Project) -> list[Task] {
    return [p --> [?:Task, status != "Done"]];
}

impl project_done(p: Project) -> list[Task] {
    return [p --> [?:Task, status == "Done"]];
}

impl project_done_in(p: Project, said: str) -> list[Task] {
    return [p --> [?:Task, status == "Done", category == said]];
}

impl project_done_since(p: Project, since: str) -> list[Task] {
    return [p --> [?:Task, status == "Done", done_at >= since]];
}

impl project_done_before(p: Project, cutoff: str) -> list[Task] {
    if not cutoff {
        return [];
    }
    return [p --> [?:Task, status == "Done", done_at < cutoff]];
}

impl done_since_count(holder: Root, since: str) -> int {
    n = 0;
    for box in [holder --> [?:Projects]] {
        n = n + len([box --> [?:Project] --> [?:Task, status == "Done", done_at >= since]]);
    }
    return n;
}

impl project_done_since_count(p: Project, since: str) -> int {
    return len([p --> [?:Task, status == "Done", done_at >= since]]);
}

impl project_done_before_in(p: Project, cutoff: str, said: str) -> list[Task] {
    if not cutoff {
        return [];
    }
    return [p --> [?:Task, status == "Done", done_at < cutoff, category == said]];
}

impl project_working(p: Project, cutoff: str) -> list[Task] {
    out = project_open(p);
    out.extend(project_done_since(p, cutoff) if cutoff else project_done(p));
    return out;
}

impl tasks_on_step(holder: Root, step: str) -> list[Task] {
    out: list[Task] = [];
    for box in [holder --> [?:Projects]] {
        out.extend([box --> [?:Project] --> [?:Task, step_id == step]]);
    }
    return out;
}

impl tasks_on_steps(holder: Root, step_ids: list[str]) -> list[Task] {
    out: list[Task] = [];
    for step in step_ids {
        out.extend(tasks_on_step(holder, step));
    }
    return out;
}

impl mismatched_on_step(holder: Root, step: str, landing: str) -> list[Task] {
    out: list[Task] = [];
    for box in [holder --> [?:Projects]] {
        out.extend([box --> [?:Project] --> [?:Task, step_id == step, status != landing]]);
    }
    return out;
}

impl done_in_window(holder: Root, lo: str, hi: str) -> list[Task] {
    seen: dict[str, bool] = {};
    out: list[Task] = [];
    for box in [holder --> [?:Projects]] {
        found: list[Task] = [];
        found.extend(
            [box --> [?:Project] --> [?:Task, status == "Done", due_date >= lo, due_date <= hi]]
        );
        found.extend(
            [box --> [?:Project] --> [?:Task, status == "Done", start_date >= lo, start_date <= hi]]
        );
        found.extend(
            [box --> [?:Project] --> [?:Task, status == "Done", start_date != "", start_date
                < lo, due_date > hi]],
        );
        for t in found {
            if jid(t) not in seen {
                seen[jid(t)] = True;
                out.append(t);
            }
        }
    }
    return out;
}

impl number_range(numbers: list[int]) -> list[int] {
    lo = numbers[0];
    hi = numbers[0];
    for n in numbers {
        if n < lo {
            lo = n;
        }
        if n > hi {
            hi = n;
        }
    }
    return [lo, hi];
}

impl tasks_by_issue(holder: Root, full_name: str, numbers: list[int]) -> list[Task] {
    out: list[Task] = [];
    if not numbers {
        return out;
    }
    if len(numbers) <= LOOKUP_ONE_BY_ONE {
        for box in [holder --> [?:Projects]] {
            for n in numbers {
                out.extend(
                    [box --> [?:Project] --> [?:Task, gh_repo == full_name, gh_issue_number == n]]
                );
            }
        }
        return out;
    }
    (lo, hi) = number_range(numbers);
    wanted: dict[int, bool] = {};
    for n in numbers {
        wanted[n] = True;
    }
    for box in [holder --> [?:Projects]] {
        for t in [box --> [?:Project] --> [?:Task, gh_repo == full_name, gh_issue_number
            >= lo, gh_issue_number <= hi]] {
            if t.gh_issue_number in wanted {
                out.append(t);
            }
        }
    }
    return out;
}

impl tasks_by_pr(holder: Root, full_name: str, numbers: list[int]) -> list[Task] {
    out: list[Task] = [];
    if not numbers {
        return out;
    }
    if len(numbers) <= LOOKUP_ONE_BY_ONE {
        for box in [holder --> [?:Projects]] {
            for n in numbers {
                out.extend(
                    [box --> [?:Project] --> [?:Task, gh_repo == full_name, pr_number == n]]
                );
            }
        }
        return out;
    }
    (lo, hi) = number_range(numbers);
    wanted: dict[int, bool] = {};
    for n in numbers {
        wanted[n] = True;
    }
    for box in [holder --> [?:Projects]] {
        for t in [box --> [?:Project] --> [?:Task, gh_repo == full_name, pr_number >= lo, pr_number
            <= hi]] {
            if t.pr_number in wanted {
                out.append(t);
            }
        }
    }
    return out;
}

impl tasks_by_pr_link(holder: Root, links: list[str], numbers: list[int]) -> list[Task] {
    out: list[Task] = [];
    if not links {
        return out;
    }
    wanted: dict[str, bool] = {};
    for link in links {
        wanted[link] = True;
    }
    found: list[Task] = unnumbered_pr_links(holder);
    if numbers {
        (lo, hi) = number_range(numbers);
        for box in [holder --> [?:Projects]] {
            found.extend([box --> [?:Project] --> [?:Task, pr_number >= lo, pr_number <= hi]]);
        }
    }
    for t in found {
        if t.pr_link in wanted {
            out.append(t);
        }
    }
    return out;
}

impl unnumbered_pr_links(holder: Root) -> list[Task] {
    out: list[Task] = [];
    for box in [holder --> [?:Projects]] {
        out.extend([box --> [?:Project] --> [?:Task, pr_number == 0, pr_link != ""]]);
    }
    return out;
}

impl children_of(holder: Root, full_name: str, number: int) -> list[Task] {
    out: list[Task] = [];
    for box in [holder --> [?:Projects]] {
        out.extend(
            [box --> [?:Project] --> [?:Task, gh_parent_repo == full_name, gh_parent_number
                == number]],
        );
    }
    return out;
}

impl earliest_synced(holder: Root, full_name: str) -> list[Task] {
    out: list[Task] = [];
    for box in [holder --> [?:Projects]] {
        out.extend(
            [box --> [?:Project] --> [?:Task, gh_repo == full_name, gh_issue_number
                > 0, gh_synced_at != "", gh_synced_at]][:1],
        );
    }
    out.sort(key=lambda (t: Task) { t.gh_synced_at });
    return out[:1];
}

impl step_column_peak(holder: Root, step: str) -> list[Task] {
    out: list[Task] = [];
    for box in [holder --> [?:Projects]] {
        out.extend([box --> [?:Project] --> [?:Task, step_id == step, -sort_order]][:2]);
    }
    out.sort(key=lambda (t: Task) { -t.sort_order });
    return out[:2];
}

impl step_column_below(holder: Root, step: str, bound: float) -> list[Task] {
    out: list[Task] = [];
    for box in [holder --> [?:Projects]] {
        out.extend(
            [box --> [?:Project] --> [?:Task, step_id == step, sort_order < bound, -sort_order]][:2]
        );
    }
    out.sort(key=lambda (t: Task) { -t.sort_order });
    return out[:2];
}

impl step_column_above(holder: Root, step: str, bound: float) -> list[Task] {
    out: list[Task] = [];
    for box in [holder --> [?:Projects]] {
        out.extend(
            [box --> [?:Project] --> [?:Task, step_id == step, sort_order > bound, sort_order]][:2]
        );
    }
    out.sort(key=lambda (t: Task) { t.sort_order });
    return out[:2];
}

impl step_column(holder: Root, step: str) -> list[Task] {
    return tasks_on_step(holder, step);
}

impl status_column_peak(holder: Root, col: str) -> list[Task] {
    out: list[Task] = [];
    for box in [holder --> [?:Projects]] {
        out.extend(
            [box --> [?:Project] --> [?:Task, status == col, step_id == "", -sort_order]][:2]
        );
    }
    out.sort(key=lambda (t: Task) { -t.sort_order });
    return out[:2];
}

impl status_column_below(holder: Root, col: str, bound: float) -> list[Task] {
    out: list[Task] = [];
    for box in [holder --> [?:Projects]] {
        out.extend(
            [box --> [?:Project] --> [?:Task, status == col, step_id == "", sort_order
                < bound, -sort_order]][:2],
        );
    }
    out.sort(key=lambda (t: Task) { -t.sort_order });
    return out[:2];
}

impl status_column_above(holder: Root, col: str, bound: float) -> list[Task] {
    out: list[Task] = [];
    for box in [holder --> [?:Projects]] {
        out.extend(
            [box --> [?:Project] --> [?:Task, status == col, step_id == "", sort_order
                > bound, sort_order]][:2],
        );
    }
    out.sort(key=lambda (t: Task) { t.sort_order });
    return out[:2];
}

impl status_column(holder: Root, col: str) -> list[Task] {
    out: list[Task] = [];
    for box in [holder --> [?:Projects]] {
        out.extend([box --> [?:Project] --> [?:Task, status == col, step_id == ""]]);
    }
    return out;
}

impl status_peak(holder: Root, col: str) -> float {
    peak = 0.0;
    for box in [holder --> [?:Projects]] {
        for t in [box --> [?:Project] --> [?:Task, status == col, -sort_order]][:1] {
            if t.sort_order > peak {
                peak = t.sort_order;
            }
        }
    }
    return peak;
}

impl sort_text(text: str) -> str {
    return text.lower().encode("utf-8").hex();
}

impl seeded_done(t: Task) -> bool {
    return t.status == "Done" and bool(t.done_at) and t.done_at == t.created_at;
}

impl task_project(t: Task) -> list[Project] {
    if t.project_id {
        p = resolve(t.project_id);
        if isinstance(p, Project) {
            return [p];
        }
    }
    return [t <-- [?:Project]];
}

impl count_task(p: Project, t: Task, delta: int) {
    p.task_total = p.task_total + delta;
    if t.status == "Done" {
        p.done_total = p.done_total + delta;
        if seeded_done(t) {
            p.seeded_done_total = p.seeded_done_total + delta;
        }
    }
    days = history_days(t);
    shift_history(p, [] if delta > 0 else days, days if delta > 0 else []);
}

impl history_days(t: Task) -> list[str] {
    if seeded_done(t) {
        return ["", ""];
    }
    finished = "";
    if t.status == "Done" {
        day = (t.done_at or t.updated_at)[:10];
        made = t.created_at[:10];
        finished = made if made and day < made else day;
    }
    return [t.created_at[:10], finished];
}

impl shift_history(p: Project, before: list[str], after: list[str]) {
    if not p.history_at or before == after {
        return;
    }
    added = dict(p.week_added);
    finished = dict(p.week_finished);
    if before {
        bump_week(added, before[0], -1);
        bump_week(finished, before[1], -1);
    }
    if after {
        bump_week(added, after[0], 1);
        bump_week(finished, after[1], 1);
    }
    p.week_added = added;
    p.week_finished = finished;
}

impl bump_week(counts: dict[str, int], day: str, delta: int) {
    week = week_start(day);
    if not week {
        return;
    }
    n = (counts[week] if week in counts else 0) + delta;
    if n > 0 {
        counts[week] = n;
    } elif week in counts {
        del counts[week];
    }
}

impl week_start(day: str) -> str {
    if len(day) < 10 or day[4] != "-" or day[7] != "-" {
        return "";
    }
    for c in day[0:4] + day[5:7] + day[8:10] {
        if not c.isdigit() {
            return "";
        }
    }
    y = int(day[0:4]);
    m = int(day[5:7]);
    d = int(day[8:10]);
    if m < 1 or m > 12 or d < 1 or d > 31 {
        return "";
    }
    yy = y - 1 if m <= 2 else y;
    era = yy // 400;
    yoe = yy - era * 400;
    doy = (153 * (m - 3 if m > 2 else m + 9) + 2) // 5 + d - 1;
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy;
    z = era * 146097 + doe - 719468;
    z = z - (z + 3) % 7;
    z = z + 719468;
    era = z // 146097;
    doe = z - era * 146097;
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365;
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100);
    mp = (5 * doy + 2) // 153;
    dd = doy - (153 * mp + 2) // 5 + 1;
    mm = mp + 3 if mp < 10 else mp - 9;
    year = yoe + era * 400 + (1 if mm <= 2 else 0);
    return str(year).zfill(4) + "-" + str(mm).zfill(2) + "-" + str(dd).zfill(2);
}

impl tally_totals(holder: Root) -> list[int] {
    total = 0;
    done = 0;
    seeded = 0;
    for p in projects_of(holder) {
        total = total + p.task_total;
        done = done + p.done_total;
        seeded = seeded + p.seeded_done_total;
    }
    return [total, done, seeded];
}

impl categories_of(holder: Root) -> list[str] {
    boxes = [holder --> [?:Projects]];
    cats = list(boxes[0].categories) if boxes else [];
    cats.sort();
    return cats;
}

impl note_category(holder: Root, said: str) {
    boxes = [holder --> [?:Projects]];
    if said and boxes and said not in boxes[0].categories {
        boxes[0].categories = boxes[0].categories + [said];
    }
}

impl forget_category(holder: Root, said: str, except_id: str) {
    boxes = [holder --> [?:Projects]];
    if not said or not boxes or said not in boxes[0].categories {
        return;
    }
    others = 0;
    for t in [boxes[0] --> [?:Project] --> [?:Task, category == said, created_at]][:2] {
        if jid(t) != except_id {
            others = others + 1;
        }
    }
    if others == 0 {
        boxes[0].categories = [c for c in boxes[0].categories if c != said];
    }
}

impl rehome_task(task: Task, target: Project) {
    for p in [task <-- [?:Project]] {
        count_task(p, task, -1);
    }
    for e in [edge task <--] {
        del e;
    }
    target ++> task;
    task.project_id = jid(target);
    count_task(target, task, 1);
}

impl projects_box(holder: Root) -> Projects {
    found = [holder --> [?:Projects]];
    if found {
        return found[0];
    }
    box = holder ++> Projects();
    on_attached(holder, box);
    return box;
}

impl members_box(holder: Root) -> Members {
    found = [holder --> [?:Members]];
    if found {
        return found[0];
    }
    box = holder ++> Members();
    on_attached(holder, box);
    return box;
}

impl roles_box(holder: Root) -> Roles {
    found = [holder --> [?:Roles]];
    if found {
        return found[0];
    }
    box = holder ++> Roles();
    on_attached(holder, box);
    return box;
}

impl filter_sets_box(holder: Root) -> FilterSets {
    found = [holder --> [?:FilterSets]];
    if found {
        return found[0];
    }
    box = holder ++> FilterSets();
    on_attached(holder, box);
    return box;
}

impl steps_box(holder: Root) -> WorkflowSteps {
    found = [holder --> [?:WorkflowSteps]];
    if found {
        return found[0];
    }
    box = holder ++> WorkflowSteps();
    on_attached(holder, box);
    return box;
}

impl logs_box(holder: Root) -> Logs {
    found = [holder --> [?:Logs]];
    if found {
        return found[0];
    }
    box = holder ++> Logs();
    on_attached(holder, box);
    return box;
}

impl agent_runs_box(holder: Root) -> AgentRuns {
    found = [holder --> [?:AgentRuns]];
    if found {
        return found[0];
    }
    box = holder ++> AgentRuns();
    on_attached(holder, box);
    return box;
}

impl agents_box(holder: Root) -> Agents {
    found = [holder --> [?:Agents]];
    if found {
        return found[0];
    }
    box = holder ++> Agents();
    on_attached(holder, box);
    return box;
}

impl ai_providers_box(holder: Root) -> AiProviders {
    found = [holder --> [?:AiProviders]];
    if found {
        return found[0];
    }
    box = holder ++> AiProviders();
    on_attached(holder, box);
    return box;
}

impl TaskNames.ids_of(t: Task) -> list[str] {
    return [who for who in t.assignee_ids if who in self.members];
}

impl TaskNames.names_of(t: Task) -> list[str] {
    return [self.members[who] for who in self.ids_of(t)];
}

impl TaskNames.named(t: Task) -> str {
    return ", ".join(self.names_of(t));
}

impl TaskNames.project_of(t: Task) -> str {
    return self.projects[t.project_id] if t.project_id in self.projects else "";
}

impl task_names(holder: Root) -> TaskNames {
    names = TaskNames();
    for m in members_of(holder) {
        names.members[jid(m)] = m.full_name();
    }
    for p in projects_of(holder) {
        names.projects[jid(p)] = p.name;
    }
    return names;
}

impl rows_from(names: TaskNames, tasks: list[Task]) -> list[TaskRow] {
    rows: list[TaskRow] = [];
    for t in tasks {
        rows.append(
            t.row_with(names.ids_of(t), names.names_of(t), t.project_id, names.project_of(t))
        );
    }
    return rows;
}

impl hydrate_rows(holder: Root, tasks: list[Task]) -> list[TaskRow] {
    return rows_from(task_names(holder), tasks);
}

impl step_view(s: WorkflowStep, steps: list[WorkflowStep]) -> StepView {
    me = jid(s);
    known: list[str] = [];
    prev_ids: list[str] = [];
    for o in steps {
        known.append(jid(o));
        for t in o.transitions {
            if t["to"] == me and jid(o) not in prev_ids {
                prev_ids.append(jid(o));
            }
        }
    }
    next_ids: list[str] = [];
    next_labels: list[str] = [];
    next_carries: list[str] = [];
    next_triggers: list[str] = [];
    next_github_labels: list[str] = [];
    next_keep_labels: list[bool] = [];
    for t in s.transitions {
        if t["to"] in known {
            next_ids.append(t["to"]);
            next_labels.append(t["label"]);
            next_carries.append(t["carries"]);
            next_triggers.append(t.get("trigger", ""));
            next_github_labels.append(t.get("github_label", ""));
            next_keep_labels.append(t.get("keep_label", "") == "yes");
        }
    }
    return StepView(
        id=jid(s),
        name=s.name,
        kind=s.kind,
        color=s.color,
        owner=s.owner,
        blurb=s.blurb,
        needs_due_date=s.needs_due_date,
        needs_pr=s.needs_pr,
        x=s.x,
        y=s.y,
        sort_order=s.sort_order,
        prev_ids=prev_ids,
        next_ids=next_ids,
        next_labels=next_labels,
        next_carries=next_carries,
        next_triggers=next_triggers,
        next_github_labels=next_github_labels,
        next_keep_labels=next_keep_labels,
    );
}

impl member_roles(m: Member) -> list[str] {
    held = [m ->:HasRole:->];
    held.sort(key=lambda (r: Role) { r.sort_order });
    return [r.name for r in held];
}

impl member_view(m: Member) -> MemberView {
    ids: list[str] = [];
    names: list[str] = [];
    for p in [m ->:OnProject:->] {
        ids.append(jid(p));
        names.append(p.name);
    }
    return MemberView(
        id=jid(m),
        name=m.full_name(),
        first_name=m.first_name,
        last_name=m.last_name,
        roles=member_roles(m),
        email=m.email,
        github_username=m.github_username,
        tags=m.tags,
        color=m.color,
        active=m.active,
        project_ids=ids,
        project_names=names,
    );
}
