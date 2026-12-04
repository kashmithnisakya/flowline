import from "@jac/runtime" { Link }

glob VIEWS: list[dict[str, str]] = [
    {"key": "board", "label": "Board", "to": "/board"},
    {"key": "flowline", "label": "Flow line", "to": "/flowlines"},
    {"key": "roadmap", "label": "Roadmap", "to": "/roadmap"},
];

def:pub ProjectHead(
    projects: list[Project], project: str, view: str, actions: any = None, children: any = None
) -> JsxElement;
