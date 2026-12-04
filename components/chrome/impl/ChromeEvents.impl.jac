impl ChromeEvents(
    onRenamed: Callable[[str], any],
    onTheme: Callable[[], any],
    onAsk: Callable[[], any],
    onWide: Callable[[bool], any],
    onNarrow: Callable[[bool], any],
) -> JsxElement {
    useEffect(
        lambda -> any {
            w: any = window;
            renamed = lambda (e: any) {
                name = str(e.detail.name or "") if e.detail else "";
                if name {
                    launch(onRenamed(name));
                }
            };
            theme = lambda (e: any) { onTheme() };
            ask = lambda (e: any) { onAsk() };
            wideQ: any = w.matchMedia("(min-width: 1280px)");
            mdQ: any = w.matchMedia("(min-width: 768px)");
            wideNow = lambda (e: any) { onWide(bool(e.matches)) };
            mdNow = lambda (e: any) { onNarrow(not bool(e.matches)) };
            launch(onWide(bool(wideQ.matches)));
            launch(onNarrow(not bool(mdQ.matches)));
            w.addEventListener("flowline:org-renamed", renamed);
            w.addEventListener("flowline:theme", theme);
            w.addEventListener("flowline:ask", ask);
            wideQ.addEventListener("change", wideNow);
            mdQ.addEventListener("change", mdNow);
            return lambda {
                w.removeEventListener("flowline:org-renamed", renamed);
                w.removeEventListener("flowline:theme", theme);
                w.removeEventListener("flowline:ask", ask);
                wideQ.removeEventListener("change", wideNow);
                mdQ.removeEventListener("change", mdNow);
            };
        },
        [],
    );
    return <></>;
}
