obj BoardData {
    has rows: list[TaskRow],
        has_more: bool,
        older: int,
        project_id: str,
        categories: list[str],
        members: list[MemberView],
        projects: list[Project],
        steps: list[StepView],
        repos: list[RepoView],
        roles: list[RoleView],
        github_connected: bool,
        webhook_live: bool,
        flow_name: str,
        template_key: str,
        github: GithubConnectionView,
        filter_sets: list[FilterSetView],
        board_filters: dict[str, str],
        board_set: str,
        board_saved: bool,
        ai_open: int = 0;
}

walker:prot BoardSnapshot {
    has page: int = 1,
        page_size: int = 500,
        done_days: int = 7,
        project_id: str = "",
        with_workspace: bool = False,
        reports: list[BoardData] = [];

    can gather with Root entry;
}
