impl key(color: str) -> str {
    return color if color in ICON else "slate";
}

impl stepIcon(color: str) -> str {
    return ICON[key(color)];
}

impl StepIcon(color: str = "slate", kind: str = "start", size: int = 14) -> JsxElement {
    return <KindGlyph kind={kind or "start"} size={size} className={stepIcon(color)} />;
}

impl StepBadge(name: str, color: str = "slate", kind: str = "", size: str = "md") -> JsxElement {
    px = 14 if size == "md" else 12;
    text = "text-[13px]" if size == "md" else "text-[12px]";
    return <span
        className={"inline-flex max-w-full min-w-0 items-center gap-1.5 font-medium whitespace-nowrap " + text}
    >
        <StepIcon color={color} kind={kind or "start"} size={px} />
        <span className="truncate">{name}</span>
    </span>;
}
