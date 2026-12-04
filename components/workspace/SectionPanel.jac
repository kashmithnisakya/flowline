glob:pub FLUSH: str = "overflow-hidden rounded-b-md [&_.surface]:rounded-none [&_.surface]:border-0";

def:pub SectionPanel(
    section: str,
    title: str,
    count: str = "",
    note: any = None,
    actions: any = None,
    flush: bool = False,
    children: any = None,
) -> JsxElement;
