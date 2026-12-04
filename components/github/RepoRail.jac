def:pub RepoRail(
    repos: list[RepoView],
    selected: str,
    onSelect: Callable[[str], any],
    onAdd: Callable[[], any],
    placeholder: int = 0,
) -> JsxElement;
