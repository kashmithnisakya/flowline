glob FIELD_LABEL: str = "text-[13px] font-medium";

def:pub TeamStep(
    orgName: str,
    projectName: str,
    orgError: str,
    projectError: str,
    saveError: str,
    busy: bool,
    onOrg: Callable[[str], any],
    onProject: Callable[[str], any],
    onSubmit: Callable[[any], any],
) -> JsxElement;
