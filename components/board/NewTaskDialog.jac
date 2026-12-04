import from "sonner" { toast }

def:pub NewTaskDialog(
    open: bool,
    form: dict[str, str],
    projects: list[Project],
    members: list[MemberView],
    saving: bool,
    columnKeys: list[str],
    columnLabels: list[str],
    colors: list[str],
    assignees: list[str],
    categories: list[str],
    onField: Callable[[str, str], any],
    onToggleAssignee: Callable[[str], any],
    onOpenChange: Callable[[bool], any],
    onCreate: Callable[[bool], any],
) -> JsxElement;
