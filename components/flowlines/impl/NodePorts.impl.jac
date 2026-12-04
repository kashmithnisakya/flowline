impl NodePorts(shown: bool = False) -> JsxElement {
    return <span aria-hidden="true">
        {
            for at in PORT_AT {
                <span
                    key={at}
                    className={"pointer-events-none absolute size-2 rounded-full border border-primary bg-card transition-opacity duration-150 " + at + (" opacity-100" if shown else " opacity-0 group-hover:opacity-100")}
                />
            }
        }
    </span>;
}
