def:pub PersonForm(
    first: str,
    last: str,
    role: str,
    firstError: str,
    busy: bool,
    onField: Callable[[str, str], any],
    onSubmit: Callable[[any], any],
) -> JsxElement;
