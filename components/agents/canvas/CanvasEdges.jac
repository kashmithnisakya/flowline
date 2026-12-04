def:pub CanvasEdges(
    nodes: list[dict[str, any]],
    edges: list[dict[str, str]],
    selEdge: str,
    onEdge: Callable[[str], any],
) -> JsxElement;
