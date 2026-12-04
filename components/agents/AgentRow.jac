import from "@jac/runtime" { Link }

def:pub AgentRow(
    agent: AgentView,
    roleName: str,
    steps: list[StepView],
    models: list[list[str]],
    busy: bool,
    onToggle: Callable[[bool], any],
    onEdit: Callable[[], any],
    onDelete: Callable[[], any],
) -> JsxElement;
