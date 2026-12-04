glob MODES: list[dict[str, str]] = [
         {"value": "view", "label": "View"},
         {"value": "edit", "label": "Edit"},
     ],
     LAYOUTS: list[dict[str, str]] = [
         {"value": "flow", "label": "Flow"},
         {"value": "lanes", "label": "Lanes"},
     ],
     PHONE_VIEWS: list[dict[str, str]] = [
         {"value": "list", "label": "List"},
         {"value": "diagram", "label": "Diagram"},
     ];

def:pub ViewSwitches(
    editing: bool = False,
    narrow: bool = False,
    showList: bool = False,
    phoneView: str = "list",
    lineView: str = "flow",
    onMode: Callable[[str], any] = None,
    onPhoneView: Callable[[str], any] = None,
    onView: Callable[[str], any] = None,
) -> JsxElement;
