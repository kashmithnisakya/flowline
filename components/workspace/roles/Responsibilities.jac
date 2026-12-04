import from "sonner" { toast }

glob BLANK: dict[str, str] = {
    "key": "",
    "instructions": "",
    "mode": "comment",
    "model": "",
    "enabled": "yes",
};

def:pub Responsibilities(
    roleId: str,
    roleName: str,
    items: list[ResponsibilityView],
    steps: list[StepView],
    aiEnabled: bool,
    onChanged: Callable[[], any],
    onOrganization: Callable[[], any],
) -> JsxElement;
