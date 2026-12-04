impl AuthBand -> JsxElement {
    return <aside
        className="dark hidden min-w-0 flex-1 flex-col justify-center gap-10 border-l bg-bg-sidebar p-12 text-foreground lg:flex"
    >
        <div aria-hidden="true" className="flex items-center">
            <span className={NODE + "border-primary"} />
            <span className={WIRE} />
            <span className={NODE + "border-primary"} />
            <span className={WIRE} />
            <span className={NODE + "border-dashed border-ai"} />
            <span className="flex-1 border-t-[3px] border-dashed border-ai" />
            <span className={NODE + "border-primary bg-primary"} />
        </div>
        <p
            className="text-[clamp(30px,3.2vw,46px)] leading-[1.04] font-bold tracking-[-0.03em] text-balance"
        >
                Draw how your team works.
                <br /><span className="text-text-tertiary">The board follows.</span></p>
    </aside>;
}
