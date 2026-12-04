glob:pub DRAG_TYPE: str = "text/x-flowline-task";

def:pub RowShell(
    taskId: str,
    className: str,
    onOpen: Callable[[], any],
    onMoveKey: Callable[[], any],
    onDropBeside: Callable[[str, str, bool], any],
    children: any = None,
) -> JsxElement;
