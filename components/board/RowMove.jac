glob TRIGGER: str = "inline-flex size-8 shrink-0 items-center justify-center rounded-full "
    "text-subtle outline-none hover:bg-accent hover:text-foreground focus-visible:outline-2 "
    "focus-visible:outline-solid focus-visible:outline-ring";

def Arrow -> JsxElement;

def:pub RowMove(
    task: TaskRow,
    open: bool,
    onOpenChange: Callable[[bool], any],
    columnKey: str,
    route: dict[str, any],
    onMove: Callable[[TaskRow, str], any],
) -> JsxElement;
