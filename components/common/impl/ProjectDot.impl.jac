impl projectDot(i: int) -> str {
    return DOTS[i % len(DOTS)];
}

impl ProjectDot(i: int = 0, className: str = "") -> JsxElement {
    return <span
        aria-hidden="true"
        className={"size-2.5 shrink-0 rounded-[3px] " + projectDot(i) + " " + className}
    />;
}
