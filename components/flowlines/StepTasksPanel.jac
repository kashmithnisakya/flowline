import from "@jac/runtime" { Link }

def:pub StepTasksPanel(
    step: StepView,
    tasks: list[TaskRow],
    loading: bool,
    scope: str,
    className: str = "",
    place: str = "",
    total: int = 0,
    hasMore: bool = False,
    loadingMore: bool = False,
    closable: bool = True,
    onMore: Callable[[], any] = None,
    onOpenTask: Callable[[str], any] = None,
    onEdit: Callable[[], any] = None,
    onClose: Callable[[], any] = None,
) -> JsxElement;
