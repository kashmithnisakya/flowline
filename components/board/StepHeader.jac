import from "@jac/runtime" { Link }

def:pub StepHeader(
    label: str,
    color: str,
    kind: str,
    count: int,
    overdue: int,
    open: bool,
    onToggle: Callable[[], any],
    onAdd: Callable[[], any] | None = None,
    owner: str = "",
    ai: list[str] = [],
) -> JsxElement;
