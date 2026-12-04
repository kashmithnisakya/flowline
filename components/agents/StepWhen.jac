def:pub StepWhen(
    draft: dict[str, any],
    steps: list[StepView],
    projects: list[Project],
    onField: Callable[[str, any], any],
    onToggleStep: Callable[[str], any],
    onToggleProject: Callable[[str], any],
) -> JsxElement;
