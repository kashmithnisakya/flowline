impl SectionPanel(
    section: str,
    title: str,
    count: str = "",
    note: any = None,
    actions: any = None,
    flush: bool = False,
    children: any = None,
) -> JsxElement {
    heading = "section-title-" + section;
    return <section
        id={"section-" + section}
        aria-labelledby={heading}
        className="surface scroll-mt-[116px] md:scroll-mt-[72px] lg:scroll-mt-6"
    >
        <SectionHeader id={heading} title={title} count={count} note={note} actions={actions} />
        <div className={FLUSH if flush else ""}>{children}</div>
    </section>;
}
