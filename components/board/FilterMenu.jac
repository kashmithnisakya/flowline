def:pub optionLabel(options: list[list[str]], value: str) -> str;

def:pub FilterMenu(
    facets: list[dict[str, any]], picked: int, anything: bool, onClear: Callable[[], any]
) -> JsxElement;
