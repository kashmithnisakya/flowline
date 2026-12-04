def:pub AgentSteps(
    step: int,
    editing: bool,
    draft: dict[str, any],
    roles: list[RoleView],
    steps: list[StepView],
    projects: list[Project],
    models: list[list[str]],
    handlers: dict[str, any],
) -> JsxElement;
