def plural(n: int, noun: str) -> str;

def:pub FlowTitle(
    lineName: str,
    steps: int = 0,
    transitions: int = 0,
    roles: int = 0,
    renaming: bool = False,
    nameDraft: str = "",
    pending: bool = False,
    onDraft: Callable[[str], any] = None,
    onRename: Callable[[], any] = None,
) -> JsxElement;
