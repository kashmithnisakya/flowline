def:pub RoadmapRow(
    t: TaskRow,
    first: str,
    last: str,
    blocked: bool,
    color: str,
    kind: str,
    win: dict[str, any],
    onOpen: Callable[[str], any],
) -> JsxElement;
