def:pub IssueMaker(
    repos: list[RepoView],
    choice: str,
    chosen: str,
    busy: bool,
    disabled: bool,
    onChoice: Callable[[str], any],
    onCreate: Callable[[], any],
) -> JsxElement;
