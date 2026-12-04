def:pub RowActions(
    label: str,
    onEdit: Callable[[], any],
    onDanger: Callable[[], any],
    editLabel: str = "Edit",
    dangerLabel: str = "Archive",
) -> JsxElement;
