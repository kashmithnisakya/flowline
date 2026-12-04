glob ORG_NAME_MAX: int = 120;

obj WorkspaceView {
    has members: list[MemberView],
        projects: list[Project],
        steps: list[StepView],
        repos: list[RepoView],
        roles: list[RoleView],
        filter_sets: list[FilterSetView],
        github_connected: bool,
        flow_name: str,
        template_key: str,
        github: GithubConnectionView,
        webhook_live: bool,
        ai_open: int = 0;
}

def workspace_view(holder: Root) -> WorkspaceView;
def read_workspace(holder: Root) -> WorkspaceView;

walker:prot GetWorkspace {
    has reports: list[WorkspaceView] = [];

    can gather with Root entry;
}

def organization_of(holder: Root) -> Organization | None;

walker:prot GetOrganization {
    has reports: list[OrganizationView] = [];

    can read with Root entry;
}

walker:prot SaveOrganization {
    has name: str = "",
        reports: list[OrganizationView] = [];

    can keep with Root entry;
}
