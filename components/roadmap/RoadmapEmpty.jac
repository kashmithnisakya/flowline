import from "@jac/runtime" { Link }

glob LINKS: dict[str, list[str]] = {
    "board": ["/board", "Open the board"],
    "new": ["/board?new=1", "New task"],
    "project": ["/workspace?tab=projects", "Add a project"],
};

def:pub RoadmapEmpty(
    text: str, action: str, onToday: Callable[[], any], busy: bool = False
) -> JsxElement;
