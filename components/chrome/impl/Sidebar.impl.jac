impl Sidebar(
    path: str,
    orgName: str,
    account: str,
    themeChoice: str,
    askOpen: bool,
    mod: str,
    onSearch: Callable[[], any],
    onAsk: Callable[[], any],
    onTheme: Callable[[str], any],
    onSignOut: Callable[[], any],
) -> JsxElement {
    return <aside
        aria-label="Navigation"
        className="sticky top-0 hidden h-dvh w-56 shrink-0 flex-col gap-1 border-r border-sidebar-border bg-sidebar px-3 pt-4 pb-3 lg:flex"
    >
        <Link
            to="/board"
            className="flex h-11 items-center gap-2.5 rounded-lg px-2.5 hover:bg-sidebar-accent"
        >
            <Mark />
            <span className="truncate text-[15px] font-semibold tracking-[-0.01em]">
                {orgName or "flowline"}
            </span>
        </Link>
        <button
            type="button"
            onClick={onSearch}
            className="mt-1.5 mb-3 flex h-[30px] items-center gap-2.5 rounded-md px-2 text-[13px] text-text-tertiary transition-colors hover:bg-bg-hover hover:text-text-primary"
        >
            <PageIcon name="search" />
            <span className="flex-1 text-left">Search</span>
            <span className="kbd">{mod + "K"}</span>
        </button>
        <nav aria-label="Pages" className="flex flex-col gap-0.5">
            <SidebarLink page={OVERVIEW} path={path} />
            <SidebarAi path={path} />
        </nav>
        <div className="mt-3"><SidebarProjects path={path} /></div>
        <div className="flex-1" />
        <button
            type="button"
            data-ask-trigger="true"
            aria-pressed={askOpen}
            title={"Ask about this workspace (" + mod + "/)"}
            onClick={onAsk}
            className={ITEM + (ITEM_ON if askOpen else "font-medium text-ai hover:bg-bg-hover")}
        >
            <AiMark />
            <span className="flex-1">Ask</span>
            <span className="kbd">{mod + "/"}</span>
        </button>
        <SidebarLink page={WORKSPACE} path={path} />
        <div className="mt-2">
            <AccountMenu
                orgName={orgName}
                account={account}
                themeChoice={themeChoice}
                onTheme={onTheme}
                onSignOut={onSignOut}
                card={True}
            />
        </div>
    </aside>;
}
