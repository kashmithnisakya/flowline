impl AiMark(running: bool = False, large: bool = False, className: str = "") -> JsxElement {
    return <span
        aria-hidden="true"
        className={"ai-mark" + (" ai-mark-run" if running else "") + (" ai-mark-lg" if large else "") + (" " + className if className else "")}
    />;
}
