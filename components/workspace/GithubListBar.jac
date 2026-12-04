glob ISSUE_STATES: list[list[str]] = [
         ["open", "Open"],
         ["closed", "Closed"],
         ["all", "Every state"],
     ],
     LIST_TABS: list[list[str]] = [["issues", "Issues"], ["pulls", "Pull requests"]];

def:pub GithubListBar(
    tab: str,
    state: str,
    countNum: str,
    countWord: str,
    listAge: str,
    showAge: bool,
    refreshing: bool,
    refreshBusy: bool,
    onTab: Callable[[str], any],
    onState: Callable[[str], any],
    onRefresh: Callable[[], any],
    children: any = None,
) -> JsxElement;
