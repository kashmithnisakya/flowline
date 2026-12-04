def:pub RoleForm(
    name: str,
    blurb: str,
    submitLabel: str,
    saving: bool,
    onName: Callable[[str], any],
    onBlurb: Callable[[str], any],
    onSubmit: Callable[[], any],
    onCancel: Callable[[], any],
) -> JsxElement;
