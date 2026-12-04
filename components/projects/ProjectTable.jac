def:pub ProjectTable(
    projects: list[Project],
    repos: list[RepoView],
    members: list[MemberView],
    openCounts: dict[str, int],
    countsReady: bool,
    onEdit: Callable[[Project], any],
    onArchive: Callable[[Project], any],
    onCreate: Callable[[], any] = None,
    placeholder: int = 0,
) -> JsxElement;
