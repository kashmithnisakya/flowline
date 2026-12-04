glob ICON_BTN: str = "flex size-[30px] items-center justify-center rounded-md text-text-secondary "
    "transition-colors hover:bg-bg-hover hover:text-text-primary";

def:pub ZoomControls(
    zoom: float,
    onOut: Callable[[], any] = None,
    onIn: Callable[[], any] = None,
    onActual: Callable[[], any] = None,
    onFit: Callable[[], any] = None,
    pending: bool = False,
) -> JsxElement;
