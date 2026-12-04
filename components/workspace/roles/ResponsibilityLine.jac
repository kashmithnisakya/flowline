def:pub ResponsibilityLine(
    label: str,
    detail: str,
    enabled: bool,
    paused: bool,
    switchLabel: str,
    onToggle: Callable[[bool], any],
    onOpen: Callable[[], any],
    onOrganization: Callable[[], any],
) -> JsxElement;
