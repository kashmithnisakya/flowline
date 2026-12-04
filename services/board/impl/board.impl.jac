impl BoardSnapshot.gather with Root entry {
    ensure_tallies(here);
    ensure_arrows(here);
    (p, size, start, end) = page_bounds(self.page, self.page_size, 50, 500);
    cutoff = done_cutoff(self.done_days);
    scoped: Project | None = None;
    if self.project_id {
        found = resolve(self.project_id);
        if isinstance(found, Project) and owned(here, found) and found.active {
            scoped = found;
        }
    }
    if scoped is None {
        scoped = default_project(here);
    }
    picked: list[Task] = [];
    older = 0;
    if scoped is not None {
        picked = project_working(scoped, cutoff);
        if cutoff {
            recent_done = 0;
            for t in picked {
                if t.status == "Done" {
                    recent_done = recent_done + 1;
                }
            }
            older = scoped.done_total - recent_done;
        }
    }
    picked.sort(key=lambda (t: Task) { jid(t); });
    order_working(picked);
    members: list[MemberView] = [];
    projects: list[Project] = [];
    steps: list[StepView] = [];
    repos: list[RepoView] = [];
    roles: list[RoleView] = [];
    connected = False;
    live = False;
    flow_name = "";
    template_key = "";
    github = GithubConnectionView();
    filter_sets: list[FilterSetView] = [];
    board_filters: dict[str, str] = {};
    board_set = "";
    board_saved = False;
    ai_open = 0;
    if self.with_workspace {
        ws = workspace_view(here);
        members = ws.members;
        projects = ws.projects;
        steps = ws.steps;
        repos = ws.repos;
        roles = ws.roles;
        connected = ws.github_connected;
        live = ws.webhook_live;
        flow_name = ws.flow_name;
        template_key = ws.template_key;
        github = ws.github;
        filter_sets = ws.filter_sets;
        ai_open = ws.ai_open;
        for box in [here --> [?:FilterSets]][:1] {
            board_filters = dict(box.board);
            board_set = box.board_set;
            board_saved = bool(box.board_at);
        }
    }
    report BoardData(
        rows=hydrate_rows(here, picked[start:end]),
        has_more=len(picked) > end,
        older=older,
        project_id=jid(scoped) if scoped is not None else "",
        categories=categories_of(here),
        members=members,
        projects=projects,
        steps=steps,
        repos=repos,
        roles=roles,
        github_connected=connected,
        webhook_live=live,
        flow_name=flow_name,
        template_key=template_key,
        github=github,
        filter_sets=filter_sets,
        board_filters=board_filters,
        board_set=board_set,
        board_saved=board_saved,
        ai_open=ai_open,
    );
}
