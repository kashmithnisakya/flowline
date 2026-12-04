def sameSet(a: list[str], b: list[str]) -> bool;

def:pub AssignMenu(
    label: str,
    values: list[str],
    names: list[str],
    selected: list[str],
    emptyText: str,
    onCommit: Callable[[list[str]], any],
    footerLabel: str = "",
    onFooter: Callable[[], any] = None,
    noneText: str = "Nothing to pick yet",
    className: str = "",
) -> JsxElement;
