glob RULES: list[dict[str, str]] = [
    {"key": "needs_due_date", "text": "Needs a due date"},
    {"key": "needs_pr", "text": "Needs a pull request"},
];

def:pub StepRules(
    needsDue: bool = False, needsPr: bool = False, onRule: Callable[[str, bool], any] = None
) -> JsxElement;
