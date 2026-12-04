impl SidebarAi(path: str) -> JsxElement {
    has active: int = cachedAiOpen();

    useEffect(
        lambda -> any {
            w: any = window;
            onView = lambda (e: any) { active = cachedAiOpen(); };
            w.addEventListener("flowline:workspace", onView);
            return lambda { w.removeEventListener("flowline:workspace", onView); };
        },
        [],
    );

    on = isCurrent(path, "/ai") or isCurrent(path, "/agent");
    return <Link
        to="/ai"
        aria-current={"page" if on else None}
        className={ITEM + (ITEM_ON if on else ITEM_OFF)}
    ><AiMark running={active > 0} />
            AI
            {
            if active > 0 {
                <span key="n" className="num ml-auto text-[12px] text-text-tertiary">
                    {str(active) + " active"}
                </span>
            }
        }</Link>;
}
