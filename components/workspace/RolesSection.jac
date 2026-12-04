import from "sonner" { toast }

def:pub RolesSection(
    members: list[MemberView] = [],
    roles: list[RoleView] = [],
    steps: list[StepView] = [],
    loading: bool = False,
    onChanged: Callable[[], any] = None,
    onPeople: Callable[[], any] = None,
    responsibilities: list[ResponsibilityView] = [],
) -> JsxElement;
