def:pub GithubConnNote(
    avatar: str, login: str, liveNow: bool, lastEventAgo: str, syncLine: str, stamps: str
) -> JsxElement;

def:pub GithubConnActions(
    syncing: bool,
    onSync: Callable[[], any],
    onResync: Callable[[], any],
    onDisconnect: Callable[[], any],
) -> JsxElement;
