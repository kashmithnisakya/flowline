glob CARRY_PICKS: list[dict[str, str]] = [
    {"key": "", "text": "Nothing"},
    {"key": "issue", "text": "Issue"},
    {"key": "pr", "text": "Pull request"},
];

def:pub EdgeEditor(
    fromName: str,
    toName: str,
    form: dict[str, str],
    left: float = 0.0,
    top: float = 0.0,
    onField: Callable[[str, str], any] = None,
    onSave: Callable[[], any] = None,
    onCancel: Callable[[], any] = None,
    onDelete: Callable[[], any] = None,
) -> JsxElement;
