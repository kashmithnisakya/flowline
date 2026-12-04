impl SiteMenu(loggedIn: bool, onClose: Callable[[], any]) -> JsxElement {
    return <div id="site-menu" className="grid gap-0.5 border-t bg-background px-2 py-2 md:hidden">
        {
            for s in SECTIONS {
                <a key={s[1]} href={s[1]} className={MENU_LINK} onClick={onClose}>{s[0]}</a>
            }
        }
        <a href={DOCS_URL} target="_blank" rel="noopener noreferrer" className={MENU_LINK}>
                Docs
            </a>
        <a href={REPO_URL} target="_blank" rel="noopener noreferrer" className={MENU_LINK}>
                Source on GitHub
            </a>
        {
            if not loggedIn {
                <a key="signin" href="/login" className={MENU_LINK}>Sign in</a>
            }
        }
    </div>;
}
