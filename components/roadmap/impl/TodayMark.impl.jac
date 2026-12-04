impl TodayMark(left: str) -> JsxElement {
    return <span
        className="pointer-events-none absolute inset-y-0 z-10 w-[1.5px] -translate-x-1/2 bg-primary"
        style={{"left": left}}
        aria-hidden="true"
    />;
}
