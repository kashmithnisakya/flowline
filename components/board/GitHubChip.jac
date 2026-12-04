def linkNumber(url: str) -> int;
def:pub ghNumber(task: TaskRow) -> int;

def:pub ghHref(task: TaskRow) -> str;

def:pub suggestsDone(task: TaskRow) -> bool;

def:pub GitHubChip(task: TaskRow, onMarkDone: Callable[[str], any]) -> JsxElement;
