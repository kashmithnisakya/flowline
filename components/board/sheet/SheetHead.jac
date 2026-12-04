glob ICON_BUTTON: str = "inline-flex size-7 items-center justify-center rounded-md "
    "text-muted-foreground hover:bg-accent hover:text-foreground";

def Arrow -> JsxElement;

def:pub SheetHead(
    prevLabel: str,
    hereLabel: str,
    hereColor: str,
    nextLabel: str,
    moveOpen: bool,
    onMoveOpen: Callable[[bool], any],
    hereKey: str,
    columnKeys: list[str],
    columnLabels: list[str],
    colors: list[str],
    steps: list[any],
    onPick: Callable[[str], any],
    deleting: bool,
    saving: bool,
    onDelete: Callable[[], any],
    onClose: Callable[[], any],
) -> JsxElement;
