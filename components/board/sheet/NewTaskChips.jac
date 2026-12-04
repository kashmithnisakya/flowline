glob CHIP: str = "h-[26px]! w-auto gap-1.5 rounded-md border border-border bg-transparent px-2 "
         "text-[12.5px] font-normal shadow-none hover:bg-bg-hover",
     ADD: str = "inline-flex h-[26px] items-center gap-1.5 rounded-md border border-dashed "
         "border-border-strong px-2 text-[12.5px] text-text-secondary hover:bg-bg-hover "
         "hover:text-text-primary";

def:pub NewTaskChips(
    form: dict[str, str],
    projects: list[Project],
    members: list[MemberView],
    columnKeys: list[str],
    columnLabels: list[str],
    colors: list[str],
    assignees: list[str],
    moreOpen: bool,
    onField: Callable[[str, str], any],
    onToggleAssignee: Callable[[str], any],
    onMore: Callable[[], any],
) -> JsxElement;
