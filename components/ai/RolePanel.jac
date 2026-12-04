import from "@jac/runtime" { Link }

def:pub RolePanel(
    roles: list[RoleView],
    steps: list[StepView],
    items: list[ResponsibilityView],
    aiEnabled: bool,
    onChanged: Callable[[], any],
) -> JsxElement;
