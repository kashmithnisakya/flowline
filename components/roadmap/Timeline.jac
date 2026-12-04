import from "react" { useEffect }

def:pub RoadmapTimeline(
    fromDate: str,
    weeks: int,
    today: str,
    groups: list[dict[str, any]],
    onOpen: Callable[[str], any],
    placeholder: int = 0,
) -> JsxElement;
