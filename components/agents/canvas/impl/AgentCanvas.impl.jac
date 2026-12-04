impl AgentCanvas(
    agent: AgentView,
    nodes: list[dict[str, any]],
    edges: list[dict[str, str]],
    steps: list[StepView],
    roles: list[RoleView],
    sel: str,
    selEdge: str,
    link: str,
    states: dict[str, str],
    onSelect: Callable[[str], any],
    onMove: Callable[[str, float, float], any],
    onDropped: Callable[[], any],
    onOut: Callable[[str], any],
    onIn: Callable[[str], any],
    onEdge: Callable[[str], any],
) -> JsxElement {
    return <div
        className="relative min-h-[470px] overflow-auto rounded-md border bg-card"
        style={{"backgroundImage": "radial-gradient(var(--border-strong) 1px, transparent 1px)", "backgroundSize": "20px 20px"}}
    >
        <div
            data-canvas="1"
            className="relative"
            style={{"width": str(CANVAS_W) + "px", "height": str(CANVAS_H) + "px"}}
        >
            <CanvasEdges nodes={nodes} edges={edges} selEdge={selEdge} onEdge={onEdge} />
            {
                for n in nodes {
                    <CanvasNode
                        key={n["id"]}
                        item={n}
                        title={nodeTitle(n["type"])}
                        text={nodeText(agent, n, steps, roles)}
                        tag={toolKind(n["cfg"]["tool"]) if n["type"] == "tool" else ""}
                        selected={sel == n["id"]}
                        state={states[n["id"]] or ""}
                        linking={link != "" and link != n["id"]}
                        onSelect={lambda { onSelect(n["id"]) }}
                        onMove={lambda (x: float, y: float) { onMove(n["id"], x, y) }}
                        onDropped={onDropped}
                        onOut={lambda { onOut(n["id"]) }}
                        onIn={lambda { onIn(n["id"]) }}
                    />
                }
            }
        </div>
    </div>;
}
