import from "@jac/runtime" { Link }

glob WORKSPACE: dict[str, str] = {"key": "workspace", "label": "Workspace", "to": "/workspace"},
     OVERVIEW: dict[str, str] = {"key": "overview", "label": "Overview", "to": "/overview"};

def:pub Sidebar(
    path: str,
    orgName: str,
    account: str,
    themeChoice: str,
    askOpen: bool,
    mod: str,
    onSearch: Callable[[], any],
    onAsk: Callable[[], any],
    onTheme: Callable[[str], any],
    onSignOut: Callable[[], any],
) -> JsxElement;
