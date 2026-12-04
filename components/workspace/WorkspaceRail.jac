import from "react" { useEffect }

def:pub WorkspaceRail(
    items: list[list[str]], current: str, onSelect: Callable[[str], any]
) -> JsxElement;
