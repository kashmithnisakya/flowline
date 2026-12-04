glob HEADS: list[list[str]] = [
    [
        "Auto import",
        "New issues arrive as tasks on your start step. Turning this on brings in the repository's "
        "existing issues on the next sync.",
    ],
    ["Merge to Done", "Move a card to Done when its issue closes or its pull request merges."],
    [
        "Done closes",
        "Writes to GitHub. Close the issue when its card moves to Done, and reopen it when the "
        "card moves back.",
    ],
    [
        "Sync labels",
        "Writes to GitHub. Add the flow line's labels as work moves. Turning this on creates the "
        "labels in the repository.",
    ],
];

def:pub GithubRepoTable(
    repos: list[RepoView],
    onOpen: Callable[[str], any],
    onAdd: Callable[[], any],
    onSync: Callable[[str, bool], any],
    onDone: Callable[[str, bool], any],
    onClose: Callable[[str, bool], any],
    onLabels: Callable[[str, bool], any],
) -> JsxElement;
