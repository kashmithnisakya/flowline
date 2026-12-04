def:pub ResponsibilityFields(
    form: dict[str, str],
    picked: list[str],
    steps: list[StepView],
    onField: Callable[[str, str], any],
    onToggleStep: Callable[[str], any],
) -> JsxElement;
