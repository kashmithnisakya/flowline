import from "@jac/runtime" { Link }

glob PR_STATE_LABEL: dict[str, str] = {
    "open": "Open",
    "closed": "Closed",
    "merged": "Merged",
    "draft": "Draft",
};
def timeAgo(iso: str) -> str;

def:pub PrTable(
    rows: list[GhPrRow],
    loading: bool,
    loadingMore: bool,
    hasMore: bool,
    state: str,
    query: str,
    onState: Callable[[str], any],
    onLoadMore: Callable[[], any],
) -> JsxElement;
