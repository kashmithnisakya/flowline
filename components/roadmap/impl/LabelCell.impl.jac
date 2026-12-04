impl LabelCell(className: str = "", children: any = None) -> JsxElement {
    return <span
        className={"sticky left-0 z-20 w-36 shrink-0 border-r bg-card px-3 sm:w-[280px] " + className}
        data-roadmap-label="true"
    >{children}</span>;
}
