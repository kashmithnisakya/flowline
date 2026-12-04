impl TabBar(path: str, askOpen: bool, onAsk: Callable[[], any]) -> JsxElement {
    overview = isCurrent(path, "/overview");
    board = (
        isCurrent(path, "/board") or isCurrent(path, "/flowlines") or isCurrent(path, "/roadmap")
    );
    more = isCurrent(path, "/workspace") or isCurrent(path, "/ai");
    return <nav
        aria-label="Pages"
        className="fixed inset-x-0 bottom-0 z-40 grid grid-cols-4 border-t bg-card pb-[env(safe-area-inset-bottom)] lg:hidden"
    >
        <Link
            to="/overview"
            aria-current={"page" if overview else None}
            className={TAB + (TAB_ON if overview else TAB_OFF)}
        ><PageIcon name="overview" size={20} />
                Overview
            </Link>
        <Link
            to="/board"
            aria-current={"page" if board else None}
            className={TAB + (TAB_ON if board else TAB_OFF)}
        ><PageIcon name="board" size={20} />
                Board
            </Link>
        <button
            type="button"
            data-ask-trigger="true"
            aria-pressed={askOpen}
            onClick={onAsk}
            className={TAB + "font-medium text-ai"}
        ><AiMark className="size-5!" />
                Ask
            </button>
        <Link
            to="/workspace"
            aria-current={"page" if more else None}
            className={TAB + (TAB_ON if more else TAB_OFF)}
        ><PageIcon name="more" size={20} />
                More
            </Link>
    </nav>;
}
