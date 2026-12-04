def:pub PeopleSection(
    members: list[MemberView],
    projects: list[Project],
    roleOptions: list[str],
    showTags: bool,
    loading: bool,
    handlers: dict[str, any],
    onCreate: Callable[[], any],
) -> JsxElement;
