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
@effects(
    reads=[
        "Member",
        "Project",
        "Role",
        "WorkflowSteps",
        "WorkflowStep",
        "Repo",
        "FilterSets",
        "FilterSet",
        "GithubConnection",
    ],
    writes=[],
)
def read_workspace(holder: Root) -> WorkspaceView;

walker:prot GetWorkspace {
    has reports: list[WorkspaceView] = [];

    can gather with Root entry;
}
