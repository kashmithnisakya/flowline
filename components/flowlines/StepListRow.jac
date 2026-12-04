def:pub StepListRow(
    step: StepView,
    outs: list[dict[str, str]],
    selected: bool = False,
    onOpen: Callable[[str], any] = None,
) -> JsxElement;
