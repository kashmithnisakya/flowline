impl restatus_tasks(holder: Root, step: WorkflowStep) {
    landing = KIND_STATUS[step.kind] if step.kind in KIND_STATUS else "In Progress";
    stamp = now_iso();
    for t in mismatched_on_step(holder, jid(step), landing) {
        t.set_status(landing, stamp);
    }
}

impl flow_pool(holder: Root, project_id: str, done_days: int) -> list[Task] {
    cutoff = done_cutoff(done_days);
    if not project_id {
        first = default_project(holder);
        return project_working(first, cutoff) if first is not None else [];
    }
    p = resolve(project_id);
    if not isinstance(p, Project) or not owned(holder, p) {
        return [];
    }
    return project_working(p, cutoff);
}

impl landing_step(t: Task, known: list[str], first_of_kind: dict[str, str]) -> str {
    if t.step_id and t.step_id in known {
        return t.step_id;
    }
    kind = STATUS_KIND[t.status] if t.status in STATUS_KIND else "active";
    if kind in first_of_kind {
        return str(first_of_kind[kind]);
    }
    return "";
}

impl safe_coord(v: float) -> float {
    if v >= 0.0 and v <= MAX_COORD {
        return v;
    }
    return 0.0;
}

impl transition(
    to: str, label: str, carries: str, trigger: str, github: str, keep: bool
) -> dict[str, str] {
    fired = trigger.strip() if trigger.strip() in TRANSITION_TRIGGERS else "";
    named = github.strip()[:50];
    return {
        "to": to,
        "label": label.strip(),
        "carries": carries.strip() if carries.strip() in CARRY_KINDS else "",
        "trigger": fired,
        "github_label": named,
        "keep_label": "yes" if keep and named else "",
    };
}

impl read_flow_line_meta(box: WorkflowSteps) -> dict[str, str] {
    return {"name": box.name, "template_key": box.template_key};
}

impl GetFlowLineMeta.start with Root entry {
    visit [here --> [?:WorkflowSteps]] else {
        report {"name": "Flow line", "template_key": ""};
    }
}

impl GetFlowLineMeta.read with WorkflowSteps entry {
    report read_flow_line_meta(here);
}

impl RenameFlowLine.start with Root entry {
    visit steps_box(here);
}

impl RenameFlowLine.rename with WorkflowSteps entry {
    if self.name.strip() {
        here.name = self.name.strip();
    }
    report {"name": here.name};
}

impl read_flow_line(
    box: WorkflowSteps, holder: Root, project_id: str, with_counts: bool, done_days: int
) -> list[StepView] {
    ensure_arrows(holder);
    views: list[StepView] = [];
    line_steps = [box --> [?:WorkflowStep]];
    ai_on = ai_enabled(holder);
    for st in line_steps {
        view = step_view(st, line_steps);
        if ai_on {
            view.ai = [catalogue_name(r.key) for r in responsibilities_on_step(holder, st)] + [
                a.name
                for a in agents_on_step(holder, st, "")
            ];
        }
        views.append(view);
    }
    views.sort(key=lambda (s: StepView) { s.sort_order });
    if not with_counts {
        return views;
    }
    ensure_tallies(holder);
    counts: dict[str, int] = {};
    titles: dict[str, list[str]] = {};
    known: list[str] = [];
    first_of_kind: dict[str, str] = {};
    for v in views {
        counts[v.id] = 0;
        titles[v.id] = [];
        known.append(v.id);
        if v.kind not in first_of_kind {
            first_of_kind[v.kind] = v.id;
        }
    }
    pool = flow_pool(holder, project_id, done_days);
    pool.sort(key=lambda (t: Task) { jid(t); });
    pool.sort(key=lambda (t: Task) { t.sort_order });
    for t in pool {
        landing = landing_step(t, known, first_of_kind);
        if landing {
            counts[landing] = int(counts[landing]) + 1;
            held = titles[landing];
            if len(held) < STEP_TITLES {
                held.append(t.title);
            }
        }
    }
    for v in views {
        v.task_count = counts[v.id];
        v.task_titles = titles[v.id];
    }
    return views;
}

impl GetFlowLine.start with Root entry {
    visit [here --> [?:WorkflowSteps]] else {
        report [];
    }
}

impl GetFlowLine.gather with WorkflowSteps entry {
    report read_flow_line(here, root, self.project_id, self.with_counts, self.done_days);
}

impl ListStepTasks.start with Root entry {
    ensure_tallies(here);
    target = resolve(self.step_id);
    if isinstance(target, WorkflowStep) and owned(here, target) {
        chosen: WorkflowStep = target;
        visit [chosen];
    } else {
        (p, size, start, end) = page_bounds(self.page, self.page_size, 50, 500);
        report TaskPage(rows=[], page=p, page_size=size, has_more=False, total=0);
    }
}

impl ListStepTasks.gather with WorkflowStep entry {
    (p, size, start, end) = page_bounds(self.page, self.page_size, 50, 500);
    wanted = jid(here);
    known: list[str] = [];
    first_of_kind: dict[str, str] = {};
    for st in steps_of(root) {
        known.append(jid(st));
        if st.kind not in first_of_kind {
            first_of_kind[st.kind] = jid(st);
        }
    }
    picked: list[Task] = [];
    for t in flow_pool(root, self.project_id, self.done_days) {
        if landing_step(t, known, first_of_kind) != wanted {
            continue;
        }
        picked.append(t);
    }
    picked.sort(key=lambda (t: Task) { jid(t); });
    picked.sort(key=lambda (t: Task) { t.sort_order });
    report TaskPage(
        rows=hydrate_rows(root, picked[start:end]),
        page=p,
        page_size=size,
        has_more=len(picked) > end,
        total=len(picked),
    );
    disengage;
}

impl ApplyTemplate.start with Root entry {
    visit steps_box(here);
}

impl ApplyTemplate.apply with WorkflowSteps entry {
    existing = [here --> [?:WorkflowStep]];
    if existing {
        views: list[StepView] = [];
        for s in existing {
            views.append(step_view(s, existing));
        }
        views.sort(key=lambda (v: StepView) { v.sort_order });
        report views;
        disengage;
    }
    chosen: dict[str, any] = {};
    for t in FLOW_LINE_TEMPLATES {
        if t["key"] == self.template_key {
            chosen = t;
        }
    }
    if not chosen {
        report [];
        disengage;
    }
    stamp = now_iso();
    made: list[WorkflowStep] = [];
    order = 1024.0;
    raw_steps: list[dict[str, any]] = chosen["steps"];
    for spec in raw_steps {
        kind = spec["kind"] if spec["kind"] in STEP_KINDS else "active";
        fresh = here ++> WorkflowStep(
            name=spec["name"],
            kind=kind,
            color=spec["color"],
            owner=str(spec["owner"]) if "owner" in spec else "",
            blurb=str(spec["blurb"]) if "blurb" in spec else "",
            needs_due_date=bool(spec["needs_due_date"]) if "needs_due_date" in spec else False,
            needs_pr=bool(spec["needs_pr"]) if "needs_pr" in spec else False,
            x=spec["x"],
            y=spec["y"],
            sort_order=order,
            created_at=stamp,
            updated_at=stamp,
        );
        on_attached(root, fresh);
        made.append(fresh);
        order = order + 1024.0;
    }
    wording: list[str] = [];
    if "link_labels" in chosen {
        wording = chosen["link_labels"];
    }
    cargo: list[str] = [];
    if "link_carries" in chosen {
        cargo = chosen["link_carries"];
    }
    fires: list[str] = [];
    if "link_triggers" in chosen {
        fires = chosen["link_triggers"];
    }
    matches: list[str] = [];
    if "link_github_labels" in chosen {
        matches = chosen["link_github_labels"];
    }
    keeps: list[bool] = [];
    if "link_keep_labels" in chosen {
        keeps = chosen["link_keep_labels"];
    }
    raw_links: list[list[int]] = chosen["links"];
    for (i, pair) in enumerate(raw_links) {
        source = made[pair[0]];
        target = made[pair[1]];
        source.transitions = source.transitions + [
            transition(
                jid(target),
                wording[i] if i < len(wording) else "",
                cargo[i] if i < len(cargo) else "",
                fires[i] if i < len(fires) else "",
                matches[i] if i < len(matches) else "",
                keeps[i] if i < len(keeps) else False,
            ),
        ];
    }
    here.template_key = self.template_key;
    if "roles" in chosen {
        raw_roles: list[dict[str, str]] = chosen["roles"];
        rbox = roles_box(root);
        held = [r.name for r in [rbox --> [?:Role]]];
        r_order = 1024.0;
        for rr in raw_roles {
            if rr["name"] not in held {
                fresh_role = rbox ++> Role(
                    name=rr["name"],
                    blurb=rr["blurb"] if "blurb" in rr else "",
                    color=rr["color"] if "color" in rr else "",
                    sort_order=r_order,
                );
                on_attached(root, fresh_role);
                held.append(rr["name"]);
            }
            r_order = r_order + 1024.0;
        }
    }
    views: list[StepView] = [];
    for m in made {
        views.append(step_view(m, made));
    }
    report views;
}

impl find_step.locate with Root entry {
    target = resolve(self.step_id);
    if isinstance(target, WorkflowStep) and owned(here, target) {
        chosen: WorkflowStep = target;
        visit [chosen];
    }
}

impl SaveStep.start with Root entry {
    self.x = safe_coord(self.x);
    self.y = safe_coord(self.y);
    if self.step_id {
        target = resolve(self.step_id);
        if isinstance(target, WorkflowStep) and owned(here, target) {
            chosen: WorkflowStep = target;
            visit [chosen];
        }
    } elif self.name.strip() {
        visit steps_box(here);
    }
}

impl SaveStep.update with WorkflowStep entry {
    if self.name.strip() {
        here.name = self.name.strip();
    }
    kind_changed = self.kind in STEP_KINDS and self.kind != here.kind;
    if self.kind in STEP_KINDS {
        here.kind = self.kind;
    }
    if kind_changed {
        restatus_tasks(root, here);
    }
    if self.color {
        here.color = self.color;
    }
    if self.owner {
        here.owner = self.owner.strip();
    }
    if self.blurb {
        here.blurb = self.blurb.strip();
    }
    here.updated_at = now_iso();
    report step_view(here, steps_of(root));
    disengage;
}

impl SaveStep.create with WorkflowSteps entry {
    stamp = now_iso();
    kind = self.kind if self.kind in STEP_KINDS else "active";
    color = self.color or KIND_COLORS[kind];
    peak = 0.0;
    for s in [here --> [?:WorkflowStep]] {
        if s.sort_order > peak {
            peak = s.sort_order;
        }
    }
    fresh = here ++> WorkflowStep(
        name=self.name.strip(),
        kind=kind,
        color=color,
        owner=self.owner.strip(),
        blurb=self.blurb.strip(),
        x=self.x,
        y=self.y,
        sort_order=peak + 1024.0,
        created_at=stamp,
        updated_at=stamp,
    );
    on_attached(root, fresh);
    report step_view(fresh, [here --> [?:WorkflowStep]]);
}

impl MoveStep.move with WorkflowStep entry {
    self.x = safe_coord(self.x);
    self.y = safe_coord(self.y);
    here.x = self.x;
    here.y = self.y;
    here.updated_at = now_iso();
    report step_view(here, steps_of(root));
    disengage;
}

impl SetStepRules.apply with WorkflowStep entry {
    here.needs_due_date = self.needs_due_date;
    here.needs_pr = self.needs_pr;
    here.updated_at = now_iso();
    report step_view(here, steps_of(root));
    disengage;
}

impl DeleteStep.remove with WorkflowStep entry {
    holder = root;
    kind = here.kind;
    if kind == "start" or kind == "done" {
        siblings = 0;
        for s in steps_of(holder) {
            if s.kind == kind and jid(s) != jid(here) {
                siblings = siblings + 1;
            }
        }
        if siblings == 0 {
            report {
                "ok": False,
                "error": "last_of_kind",
                "message": (
                    "This is the only "
                    + kind
                    + " step. Give another step that kind first, then delete this one."
                ),
            };
            disengage;
        }
    }
    gone = jid(here);
    for t in tasks_on_step(holder, gone) {
        t.step_id = "";
    }
    for s in steps_of(holder) {
        kept = [t for t in s.transitions if t["to"] != gone];
        if len(kept) != len(s.transitions) {
            s.transitions = kept;
        }
    }
    doomed = here;
    del doomed;
    report {"ok": True, "deleted": gone};
    disengage;
}

impl DeleteFlowLine.start with Root entry {
    visit [here --> [?:WorkflowSteps]] else {
        report {"ok": True, "deleted": 0};
    }
}

impl DeleteFlowLine.wipe with WorkflowSteps entry {
    steps = [here --> [?:WorkflowStep]];
    gone: list[str] = [];
    for s in steps {
        gone.append(jid(s));
    }
    for t in tasks_on_steps(root, gone) {
        t.step_id = "";
    }
    for s in steps {
        del s;
    }
    here.template_key = "";
    report {"ok": True, "deleted": len(gone)};
}

impl LinkTransition.start with Root entry {
    ensure_arrows(here);
    source = resolve(self.from_id);
    target = resolve(self.to_id);
    if not isinstance(source, WorkflowStep) or not owned(here, source) {
        report {"ok": False, "error": "not_found"};
        disengage;
    }
    if not isinstance(target, WorkflowStep) or not owned(here, target) {
        report {"ok": False, "error": "not_found"};
        disengage;
    }
    chosen: WorkflowStep = source;
    visit [chosen];
}

impl LinkTransition.link with WorkflowStep entry {
    source = here;
    target = resolve(self.to_id);
    if not isinstance(target, WorkflowStep) {
        disengage;
    }
    if jid(source) == jid(target) {
        report {"ok": False, "error": "self_link", "message": "A step cannot flow into itself."};
        disengage;
    }
    fresh = transition(
        jid(target), self.label, self.carries, self.trigger, self.github_label, False
    );
    to = fresh["to"];
    kept: list[dict[str, str]] = [];
    duplicate = False;
    for t in source.transitions {
        if t["to"] == to {
            duplicate = True;
            had = transition(
                to,
                t["label"],
                t["carries"],
                t.get("trigger", ""),
                t.get("github_label", ""),
                t.get("keep_label", "") == "yes",
            );
            kept.append(
                transition(
                    to,
                    fresh["label"] or had["label"],
                    fresh["carries"] or had["carries"],
                    fresh["trigger"] or had["trigger"],
                    fresh["github_label"] or had["github_label"],
                    had["keep_label"] == "yes",
                ),
            );
        } else {
            kept.append(t);
        }
    }
    if not duplicate {
        kept.append(fresh);
    }
    source.transitions = kept;
    report {"ok": True, "linked": True, "duplicate": duplicate};
}

impl LabelTransition.start with Root entry {
    ensure_arrows(here);
    source = resolve(self.from_id);
    target = resolve(self.to_id);
    if not isinstance(source, WorkflowStep) or not owned(here, source) {
        report {"ok": False, "error": "not_found"};
        disengage;
    }
    if not isinstance(target, WorkflowStep) or not owned(here, target) {
        report {"ok": False, "error": "not_found"};
        disengage;
    }
    chosen: WorkflowStep = source;
    visit [chosen];
}

impl LabelTransition.relabel with WorkflowStep entry {
    source = here;
    target = resolve(self.to_id);
    if not isinstance(target, WorkflowStep) {
        disengage;
    }
    fresh = transition(
        jid(target), self.label, self.carries, self.trigger, self.github_label, self.keep_label
    );
    found = False;
    kept: list[dict[str, str]] = [];
    for t in source.transitions {
        if t["to"] == fresh["to"] {
            found = True;
            kept.append(fresh);
        } else {
            kept.append(t);
        }
    }
    if not found {
        report {"ok": False, "error": "not_found"};
        disengage;
    }
    if fresh["trigger"] == "label" and not fresh["github_label"] {
        report {
            "ok": False,
            "error": "match_required",
            "message": "Name the label that moves work along this arrow.",
        };
        disengage;
    }
    source.transitions = kept;
    report {
        "ok": True,
        "label": fresh["label"],
        "carries": fresh["carries"],
        "trigger": fresh["trigger"],
        "github_label": fresh["github_label"],
        "keep_label": fresh["keep_label"] == "yes",
    };
}

impl UnlinkTransition.start with Root entry {
    source = resolve(self.from_id);
    target = resolve(self.to_id);
    if not isinstance(source, WorkflowStep) or not owned(here, source) {
        report {"ok": False, "error": "not_found"};
        disengage;
    }
    if not isinstance(target, WorkflowStep) or not owned(here, target) {
        report {"ok": False, "error": "not_found"};
        disengage;
    }
    chosen: WorkflowStep = source;
    visit [chosen];
}

impl UnlinkTransition.unlink with WorkflowStep entry {
    source = here;
    target = resolve(self.to_id);
    if not isinstance(target, WorkflowStep) {
        disengage;
    }
    to = jid(target);
    source.transitions = [t for t in source.transitions if t["to"] != to];
    report {"ok": True, "unlinked": True};
}
