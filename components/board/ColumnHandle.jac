def:pub ColumnHandle(
    label: str,
    width: int,
    lo: int,
    hi: int,
    onResize: Callable[[float, bool], any],
    onFit: Callable[[], any],
) -> JsxElement;
