glob:pub REPO_COLS: str = "grid grid-cols-[minmax(0,1.4fr)_minmax(0,1fr)_repeat(4,84px)] "
    "items-center gap-x-3 px-4";

def RepoSwitch(label: str, repo: str, checked: bool, onFlip: Callable[[bool], any]) -> JsxElement;

def:pub GithubRepoRow(
    repo: RepoView,
    onOpen: Callable[[str], any],
    onSync: Callable[[str, bool], any],
    onDone: Callable[[str, bool], any],
    onClose: Callable[[str, bool], any],
    onLabels: Callable[[str, bool], any],
) -> JsxElement;
