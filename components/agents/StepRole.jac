def:pub StepRole(
    draft: dict[str, any],
    roles: list[RoleView],
    editing: bool,
    onPick: Callable[[str], any],
    onField: Callable[[str, any], any],
    onAll: Callable[[], any],
) -> JsxElement;
