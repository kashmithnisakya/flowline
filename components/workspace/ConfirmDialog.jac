def:pub ConfirmDialog(
    open: bool,
    title: str,
    body: str,
    confirmLabel: str,
    busy: bool,
    onConfirm: Callable[[], any],
    onOpenChange: Callable[[bool], any],
) -> JsxElement;
