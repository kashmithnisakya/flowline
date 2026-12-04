import from "@jac/runtime" { Link }

def Placeholder(rows: int) -> JsxElement;

def:pub NeedsYou(
    groups: list[dict[str, any]],
    pending: bool = False,
    failNote: str = "",
    onRetry: any = None,
    placeholder: bool = False,
    placeholderRows: list[int] | None = None,
) -> JsxElement;
