import from "@jac/runtime" { Link }

glob TAB: str = "flex h-14 flex-col items-center justify-center gap-1 text-xs ",
     TAB_ON: str = "font-semibold text-foreground",
     TAB_OFF: str = "font-medium text-muted-foreground";

def:pub TabBar(path: str, askOpen: bool, onAsk: Callable[[], any]) -> JsxElement;
