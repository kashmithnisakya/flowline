import from "@jac/runtime" { Link }

def:pub RoadmapToolbar(
    rangeLabel: str,
    onEarlier: Callable[[], any],
    onToday: Callable[[], any],
    onLater: Callable[[], any],
    summary: str = "",
    undated: int = 0,
    busy: bool = False,
) -> JsxElement;
