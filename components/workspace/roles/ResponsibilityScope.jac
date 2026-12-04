glob MODES: list[list[str]] = [
    ["comment", "Comment only", "Leaves a review with comments. The task stays where it is."],
    [
        "request_changes",
        "Request changes",
        "A blocking problem sends the task back along the flow line.",
    ],
];

def Pick(label: str, on: bool, onClick: Callable[[], any]) -> JsxElement;

def:pub ResponsibilityScope(
    mode: str,
    picked: list[str],
    steps: list[StepView],
    onField: Callable[[str, str], any],
    onToggleStep: Callable[[str], any],
) -> JsxElement;
