def:pub WipeDialog(
    open: bool,
    summary: str,
    wiping: bool = False,
    forTemplate: bool = False,
    onCancel: Callable[[], any] = None,
    onConfirm: Callable[[], any] = None,
) -> JsxElement;
