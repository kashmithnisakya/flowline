def roleNameOf(roles: list[RoleView], id: str) -> str;

def:pub AgentTable(
    agents: list[AgentView],
    roles: list[RoleView],
    steps: list[StepView],
    models: list[list[str]],
    busyId: str,
    loading: bool,
    onCreate: Callable[[], any],
    onToggle: Callable[[str, bool], any],
    onEdit: Callable[[AgentView], any],
    onDelete: Callable[[AgentView], any],
) -> JsxElement;
