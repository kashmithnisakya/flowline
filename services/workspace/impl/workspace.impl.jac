impl workspace_view(holder: Root) -> WorkspaceView {
    members: list[MemberView] = [];
    for m in members_of(holder) {
        members.append(member_view(m));
    }
    members.sort(key=lambda (m: MemberView) { m.name });
    projects = projects_of(holder);
    projects.sort(key=lambda (pr: Project) { pr.name });
    steps: list[StepView] = [];
    line_steps = steps_of(holder);
    ai_on = ai_enabled(holder);
    for st in line_steps {
        view = step_view(st, line_steps);
        if ai_on {
            view.ai = [catalogue_name(r.key) for r in responsibilities_on_step(holder, st)] + [
                a.name
                for a in agents_on_step(holder, st, "")
            ];
        }
        steps.append(view);
    }
    steps.sort(key=lambda (s: StepView) { s.sort_order });
    repos: list[RepoView] = [];
    for r in [holder --> [?:Repo]] {
        repos.append(repo_view(r));
    }
    repos.sort(key=lambda (rv: RepoView) { rv.full_name });
    roles: list[RoleView] = [];
    for ro in roles_of(holder) {
        roles.append(role_view(ro));
    }
    roles.sort(key=lambda (rl: RoleView) { rl.sort_order });
    filter_sets: list[FilterSetView] = [filter_set_view(fs) for fs in filter_sets_of(holder)];
    filter_sets.sort(key=lambda (fv: FilterSetView) { fv.id });
    filter_sets.sort(key=lambda (fv: FilterSetView) { fv.name.lower() });
    flow_name = "Flow line";
    template_key = "";
    for box in [holder --> [?:WorkflowSteps]] {
        flow_name = box.name;
        template_key = box.template_key;
    }
    c = connection_of(holder);
    ensure_bound(holder, c);
    github = connection_view(c);
    return WorkspaceView(
        members=members,
        projects=projects,
        steps=steps,
        repos=repos,
        roles=roles,
        filter_sets=filter_sets,
        github_connected=github.connected,
        flow_name=flow_name,
        template_key=template_key,
        github=github,
        webhook_live=github.connected
            and minutes_since(github.webhook_seen_at) < LIVE_WINDOW_MINUTES,
        ai_open=open_run_count(holder),
    );
}

impl read_workspace(holder: Root) -> WorkspaceView {
    ensure_tallies(holder);
    ensure_arrows(holder);
    return workspace_view(holder);
}

impl GetWorkspace.gather with Root entry {
    report read_workspace(here);
}

impl organization_of(holder: Root) -> Organization | None {
    found = [holder --> [?:Organization]];
    return found[0] if found else None;
}

impl GetOrganization.read with Root entry {
    kept = organization_of(here);
    report OrganizationView(name=kept.name if kept is not None else "");
}

impl SaveOrganization.keep with Root entry {
    said = self.name.strip()[:ORG_NAME_MAX];
    kept = organization_of(here);
    if kept is None {
        made = Organization(name=said);
        here ++> made;
    } else {
        kept.name = said;
    }
    report OrganizationView(name=said);
}
