glob HINT_VIEW: str = "Click a step to see its work. In Edit, drag to connect.",
     HINT_EDIT: str = "Changes save as you go. Drag from a step's edge to connect.";

def:pub FlowToolbar(
    editing: bool = False,
    narrow: bool = False,
    showList: bool = False,
    phoneView: str = "list",
    lineView: str = "flow",
    zoom: float = 1.0,
    pending: bool = False,
    busy: bool = False,
    onMode: Callable[[str], any] = None,
    onPhoneView: Callable[[str], any] = None,
    onView: Callable[[str], any] = None,
    onZoom: Callable[[int], any] = None,
    onActual: Callable[[], any] = None,
    onFit: Callable[[], any] = None,
    onTemplates: Callable[[], any] = None,
    onAdd: Callable[[], any] = None,
    onRename: Callable[[], any] = None,
    onWipe: Callable[[], any] = None,
) -> JsxElement;
