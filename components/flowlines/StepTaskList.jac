def:pub StepTaskList(
    tasks: list[TaskRow],
    count: int,
    loading: bool,
    scope: str,
    today: str,
    hasMore: bool = False,
    loadingMore: bool = False,
    onMore: Callable[[], any] = None,
    onOpenTask: Callable[[str], any] = None,
) -> JsxElement;
