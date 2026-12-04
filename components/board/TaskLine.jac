def:pub TaskLine(
    task: TaskRow,
    today: str,
    color: str,
    kind: str,
    selected: bool,
    columnKey: str,
    doneKey: str,
    route: dict[str, any],
    onOpen: Callable[[TaskRow], any],
    onMove: Callable[[TaskRow, str], any],
    onDropBeside: Callable[[str, str, bool], any],
) -> JsxElement;
