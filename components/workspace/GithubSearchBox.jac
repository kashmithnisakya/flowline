def:pub GithubSearchBox(
    label: str,
    draft: str,
    committed: str,
    onDraft: Callable[[str], any],
    onRun: Callable[[], any],
    onClear: Callable[[], any],
) -> JsxElement;
