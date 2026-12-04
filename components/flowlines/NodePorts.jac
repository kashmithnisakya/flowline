glob PORT_AT: list[str] = [
    "left-1/2 top-0 -translate-x-1/2 -translate-y-1/2",
    "bottom-0 left-1/2 -translate-x-1/2 translate-y-1/2",
    "left-0 top-1/2 -translate-x-1/2 -translate-y-1/2",
    "right-0 top-1/2 translate-x-1/2 -translate-y-1/2",
];

def:pub NodePorts(shown: bool = False) -> JsxElement;
