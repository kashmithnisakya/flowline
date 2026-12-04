import from "react" { useEffect }

glob EDGE_EDITOR_H: float = 470.0,
     EDGE_EDITOR_W: float = 320.0,
     AI_CHIP_H: float = 28.0,
     NODE_CHROME: float = 48.0,
     CHIP_FONT: str = "12px 'Geist Variable', Arial, sans-serif",
     NAME_FONT: str = "600 13px 'Geist Variable', Arial, sans-serif",
     META_FONT: str = "12px 'Geist Variable', Arial, sans-serif",
     CHIP_MIN_ZOOM: float = 0.45;

glob MEASURE: dict[str, any] = {"ctx": None, "cache": {}};
def textWidth(text: str, font: str, perChar: float) -> float;

def clearMeasure;
def bandAnchors(anchors: list[list[float]], lo: float, hi: float) -> list[list[float]];
def edgeFields(l: dict[str, any]) -> dict[str, str];

def:pub FlowCanvas(
    steps: list[StepView],
    live: dict[str, list[float]] = {},
    selectedId: str = "",
    connectFrom: str = "",
    selectedEdge: str = "",
    edgeForm: dict[str, str] = {},
    zoom: float = 1.0,
    panX: float = 0.0,
    panY: float = 0.0,
    editing: bool = False,
    dragId: str = "",
    lanes: list[dict[str, any]] = [],
    laneOf: dict[str, str] = {},
    laneCols: dict[str, int] = {},
    laneLabelW: float = LANE_LABEL_W,
    stepTitles: dict[str, list[str]] = {},
    canvasRef: Ref[any] = None,
    layoutRef: Ref[any] = None,
    viewportRef: Ref[any] = None,
    onSelect: Callable[[str], any] = None,
    onSelectEdge: Callable[[str, dict[str, str]], any] = None,
    onEdgeField: Callable[[str, str], any] = None,
    onSaveEdge: Callable[[str, str, dict[str, str]], any] = None,
    onDeleteEdge: Callable[[str, str], any] = None,
    onCanvasClick: Callable[[], any] = None,
    onAddStep: Callable[[], any] = None,
) -> JsxElement;
