def:pub AutomationRow(
    id: str,
    title: str,
    detail: str,
    checked: bool,
    onChange: Callable[[bool], any],
    writes: bool = False,
    first: bool = False,
) -> JsxElement;
