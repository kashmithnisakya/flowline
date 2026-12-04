glob STEP_NAMES: list[str] = ["Role", "When", "Tools", "Prompt", "Model"];

def:pub AgentDialog(
    open: bool,
    editing: bool,
    step: int,
    draft: dict[str, any],
    roles: list[RoleView],
    steps: list[StepView],
    projects: list[Project],
    models: list[list[str]],
    saving: bool,
    handlers: dict[str, any],
) -> JsxElement;
