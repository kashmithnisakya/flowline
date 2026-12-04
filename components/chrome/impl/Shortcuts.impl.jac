impl Shortcuts(onPalette: Callable[[], any], onAsk: Callable[[], any]) -> JsxElement {
    useEffect(
        lambda -> any {
            onKey = lambda (e: any) {
                live = jacIsLoggedIn() and str(window.location.pathname) not in QUIET_PATHS;
                if live and (e.metaKey or e.ctrlKey) {
                    key = str(e.key).lower();
                    if key == "k" {
                        e.preventDefault();
                        launch(onPalette());
                    } elif key == "/" or e.code == "Slash" {
                        e.preventDefault();
                        launch(onAsk());
                    }
                }
            };
            window.addEventListener("keydown", onKey);
            return lambda { window.removeEventListener("keydown", onKey); };
        },
        [],
    );
    return <></>;
}
