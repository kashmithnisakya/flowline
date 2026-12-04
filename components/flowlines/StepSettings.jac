def:pub StepSettings(
    form: dict[str, str],
    roleOptions: list[str] = [],
    onField: Callable[[str, str], any] = None,
    onNameCommit: Callable[[], any] = None,
) -> JsxElement;
