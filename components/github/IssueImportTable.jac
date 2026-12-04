glob STATUSES: list[str] = [
    "Backlog",
    "In Progress",
    "Review",
    "Changes Requested",
    "Done",
    "Blocked",
];

import from "@jac/runtime" { Link }

def:pub IssueImportTable(
    rows: list[GhIssueRow],
    loading: bool,
    loadingMore: bool,
    hasMore: bool,
    state: str,
    selected: list[int],
    projectName: str,
    projects: list[Project],
    projectId: str,
    status: str,
    steps: list[StepView],
    stepId: str,
    importing: bool,
    query: str,
    onState: Callable[[str], any],
    onToggle: Callable[[int], any],
    onProject: Callable[[str], any],
    onStatus: Callable[[str], any],
    onStep: Callable[[str], any],
    onImport: Callable[[], any],
    onLoadMore: Callable[[], any],
    onClear: Callable[[], any],
) -> JsxElement;
