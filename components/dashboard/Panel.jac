import from "@jac/runtime" { Link }

glob:pub PANEL_LINK: str = "meta underline decoration-border-strong underline-offset-[3px] "
    "hover:text-text-primary";

def:pub Panel(
    id: str,
    title: str,
    aside: any = None,
    busy: bool = False,
    className: str = "",
    flush: bool = False,
    children: any = None,
) -> JsxElement;

def:pub EmptyLine(text: str, action: str, to: str) -> JsxElement;
