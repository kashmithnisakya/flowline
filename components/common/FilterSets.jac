import from "sonner" { toast }

glob NAME_MAX: int = 60;

def Bookmark(filled: bool) -> JsxElement;

def Chevron -> JsxElement;

def:pub FilterSetMenu(
    sets: list[FilterSetView],
    activeId: str,
    filters: dict[str, str],
    members: list[MemberView],
    onApply: Callable[[FilterSetView], any],
    onAll: Callable[[], any],
    onSaved: Callable[[FilterSetView], any],
    onDeleted: Callable[[str], any],
    loading: bool = False,
    lastName: str = "",
) -> JsxElement;
