impl isCurrent(path: str, to: str) -> bool {
    if to == "/workspace" and path == "/github" {
        return True;
    }
    return path == to or path.startswith(to + "/");
}

impl SidebarLink(page: dict[str, str], path: str) -> JsxElement {
    on = isCurrent(path, page["to"]);
    return <Link
        to={page["to"]}
        aria-current={"page" if on else None}
        className={ITEM + (ITEM_ON if on else ITEM_OFF)}
    ><PageIcon name={page["key"]} size={16} />{page["label"]}</Link>;
}
