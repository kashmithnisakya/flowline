impl ReconnectBanner(busy: bool, onReconnect: Callable[[], any]) -> JsxElement {
    return <div
        className="surface flex flex-wrap items-center justify-between gap-3 border-warning/60 p-3"
    >
        <div className="flex min-w-0 items-start gap-2.5">
            <WarnIcon size={16} className="mt-0.5 shrink-0 text-warning" />
            <div className="min-w-0 space-y-0.5">
                <div className="text-sm font-medium">
                        GitHub rejected the last request
                    </div>
                <p className="text-xs text-muted-foreground">
                        The installation was removed, or its repository access changed. Reconnect to grant it again. Nothing on the board is affected.
                    </p>
            </div>
        </div>
        <Button size="sm" onClick={onReconnect} disabled={busy}>
            {
                if busy {
                    <Spinner key="sp" />
                }
            }
            {"Opening GitHub…" if busy else "Reconnect"}
        </Button>
    </div>;
}
