glob:pub ROLE_GRID: str = "grid grid-cols-[minmax(0,1fr)_auto] items-center gap-x-4 gap-y-1 "
    "md:grid-cols-[minmax(0,1.2fr)_minmax(0,1fr)_minmax(0,1fr)_minmax(0,1fr)_40px]";

def:pub RoleRow(
    card: dict[str, str],
    steps: list[StepView],
    items: list[ResponsibilityView],
    memberIds: list[str],
    memberNames: list[str],
    holders: list[str],
    onPeople: Callable[[], any],
    onHolders: Callable[[list[str]], any],
    onRename: Callable[[], any],
    onDelete: Callable[[], any],
) -> JsxElement;
