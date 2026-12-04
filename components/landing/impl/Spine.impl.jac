impl SpineStep(anchor: str, tone: str = "", children: any = None) -> JsxElement {
    return <section id={anchor} className={"lp-step " + tone}>
        <span className="lp-node" aria-hidden="true" />
        {children}
    </section>;
}

impl StepCopy(label: str, body: str = "", children: any = None) -> JsxElement {
    return <div className="flex flex-col gap-3.5">
        <p className="lp-eyebrow">{label}</p>
        <h2 className="lp-h2">{children}</h2>
        {
            if body {
                <p key="body" className="lp-body">{body}</p>
            }
        }
    </div>;
}
