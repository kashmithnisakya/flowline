def:pub InspectTrigger(
    steps: list[StepView],
    picked: list[str],
    event: str,
    onToggleStep: Callable[[str], any],
    onEvent: Callable[[str], any],
) -> JsxElement;
