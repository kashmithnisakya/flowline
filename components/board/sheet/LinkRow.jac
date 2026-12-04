def OpenLink(url: str) -> JsxElement;

def:pub LinkRow(
    label: str,
    aria: str,
    placeholder: str,
    value: str,
    onChange: Callable[[str], any],
    state: str = "",
) -> JsxElement;
