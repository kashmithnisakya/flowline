def:pub NodeHeader(
    title: str,
    ai: bool,
    x: float,
    y: float,
    onSelect: Callable[[], any],
    onMove: Callable[[float, float], any],
    onDropped: Callable[[], any],
) -> JsxElement;
