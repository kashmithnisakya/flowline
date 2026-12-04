impl tell {
    w: any = window;
    w.dispatchEvent(new(w.CustomEvent, "flowline:proposal"));
}

impl currentProposal -> any {
    return CELL["proposal"];
}

impl showProposal(proposal: any) {
    CELL["proposal"] = proposal;
    tell();
}

impl clearProposal {
    CELL["proposal"] = None;
    tell();
}
