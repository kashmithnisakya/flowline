import from "@jac/runtime" { Link }

glob:pub ITEM: str = "flex h-[30px] w-full items-center gap-2.5 rounded-md px-2 text-left "
             "text-[13px] transition-colors ",
         ITEM_ON: str = "bg-bg-selected font-medium text-text-primary",
         ITEM_OFF: str = "text-text-secondary hover:bg-bg-hover hover:text-text-primary";
def:pub isCurrent(path: str, to: str) -> bool;

def:pub SidebarLink(page: dict[str, str], path: str) -> JsxElement;
