def:pub StepTools(
    draft: dict[str, any],
    onToggleDuty: Callable[[str], any],
    onAccess: Callable[[str, bool], any],
    onToggleTool: Callable[[str], any],
    onField: Callable[[str, any], any],
) -> JsxElement;
