glob DUE_TINT: dict[str, str] = {
    "overdue": "text-danger",
    "soon": "text-warning",
    "": "text-text-tertiary",
};

def:pub StepTaskRow(task: TaskRow, today: str, onOpen: Callable[[str], any] = None) -> JsxElement;
