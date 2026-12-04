impl PropRow(label: str, children: any = None, top: bool = False) -> JsxElement {
    return <div
        className={"grid min-h-8 grid-cols-[6rem_minmax(0,1fr)] gap-x-2 " + ("items-start" if top else "items-center")}
    >
        <dt className={"text-[13px] text-text-tertiary " + ("pt-1.5" if top else "")}>{label}</dt>
        <dd className="m-0 min-w-0">{children}</dd>
    </div>;
}
