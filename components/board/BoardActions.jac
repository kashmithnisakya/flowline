def:pub BoardActions(
    ghConnected: bool,
    syncing: bool,
    syncNote: str,
    busy: bool,
    onSync: Callable[[], any],
    onNew: Callable[[], any],
) -> JsxElement;
