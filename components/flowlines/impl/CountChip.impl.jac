impl CountChip(count: int, kind: str = "", color: str = "slate") -> JsxElement {
    return <span
        className="num shrink-0 rounded-md bg-bg-surface px-1.5 text-xs leading-5 text-text-secondary"
    >{str(count) + (" done" if kind == "done" else " open")}</span>;
}
