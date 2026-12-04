def Chip(
    label: str, on: bool, onClick: Callable[[], any], removable: bool = False, hint: str = ""
) -> JsxElement;

def:pub MemberDialog(
    open: bool,
    editing: bool,
    form: dict[str, str],
    roles: list[str],
    memberTags: list[str],
    allTags: list[str],
    projects: list[Project],
    selectedProjectIds: list[str],
    saving: bool,
    onField: Callable[[str, str], any],
    onAddRole: Callable[[], any],
    onAddTag: Callable[[], any],
    onRemoveRole: Callable[[str], any],
    onToggleTag: Callable[[str], any],
    onToggleProject: Callable[[str], any],
    onOpenChange: Callable[[bool], any],
    onSave: Callable[[], any],
    roleOptions: list[str] = [],
    onToggleRole: Callable[[str], any] = None,
) -> JsxElement;
