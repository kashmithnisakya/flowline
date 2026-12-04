def:pub RepoAutomation(
    repo: RepoView,
    onSync: Callable[[bool], any],
    onDone: Callable[[bool], any],
    onClose: Callable[[bool], any],
    onLabels: Callable[[bool], any],
) -> JsxElement;
