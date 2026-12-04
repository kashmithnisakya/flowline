def:pub FlowStep(
    choice: str,
    keys: list[str],
    saveError: str,
    busy: bool,
    onPick: Callable[[str], any],
    onKey: Callable[[KeyboardEvent, int, list[str]], any],
    onSubmit: Callable[[any], any],
    onBack: Callable[[], any],
    onDraw: Callable[[], any],
) -> JsxElement;
