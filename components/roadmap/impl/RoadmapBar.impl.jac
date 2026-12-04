impl RoadmapBar(
    first: str,
    last: str,
    win: dict[str, any],
    who: str = "",
    late: bool = False,
    done: bool = False,
    blocked: bool = False,
) -> JsxElement {
    css = spanStyle(first, last, win["origin"], win["total"]);
    if blocked and not done {
        css["backgroundImage"] = HATCH;
    }
    tone = "done" if done else ("late" if late else "open");
    edges = ("rounded-l-[5px] " if first >= win["fromDate"] else "")
        + ("rounded-r-[5px] " if last <= win["lastDay"] else "");
    return <span
        className={"pointer-events-none absolute top-[6px] flex h-5 items-center border px-[7px] text-xs " + edges + TONE[tone]}
        style={css}
        aria-hidden="true"
    ><span className="truncate">{who}</span></span>;
}
