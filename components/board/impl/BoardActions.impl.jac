impl BoardActions(
    ghConnected: bool,
    syncing: bool,
    syncNote: str,
    busy: bool,
    onSync: Callable[[], any],
    onNew: Callable[[], any],
) -> JsxElement {
    return <>
        {
            if ghConnected {
                <Button key="sync" variant="ghost" disabled={syncing} onClick={onSync}>
                    {
                        if syncing {
                            <Spinner key="sp" />
                        }
                    }
                    <span>{(syncNote or "Syncing…") if syncing else "Sync GitHub"}</span>
                </Button>
            }
        }
        <Button disabled={busy} onClick={onNew}>
                New task
                <span aria-hidden="true" className="kbd kbd-on-accent ml-0.5 max-md:hidden">
                    N
                </span></Button>
    </>;
}
