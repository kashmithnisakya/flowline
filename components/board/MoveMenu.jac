glob SWATCH: dict[str, str] = {
    "sky": "bg-step-sky",
    "indigo": "bg-step-indigo",
    "amber": "bg-step-amber",
    "rose": "bg-step-rose",
    "emerald": "bg-step-emerald",
    "slate": "bg-step-slate",
};

def:pub swatchFor(color: str) -> str;
def:pub routeFrom(current: str, keys: list[str], steps: list[StepView]) -> dict[str, list[str]];

def:pub MoveMenu(
    open: bool,
    onOpenChange: Callable[[bool], any],
    current: str,
    keys: list[str],
    labels: list[str],
    colors: list[str],
    steps: list[StepView],
    onPick: Callable[[str], any],
    triggerClass: str = "",
    triggerLabel: str = "Move to another step",
    showLabel: bool = False,
    align: str = "start",
    onClosed: Callable[[], any] = None,
) -> JsxElement;
