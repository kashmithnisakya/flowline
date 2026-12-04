def:pub FilterSheet(
    open: bool,
    facets: list[dict[str, any]],
    hideDone: bool,
    doneLabel: str,
    countLabel: str,
    anything: bool,
    onOpenChange: Callable[[bool], any],
    onHideDone: Callable[[], any],
    onClear: Callable[[], any],
) -> JsxElement;
