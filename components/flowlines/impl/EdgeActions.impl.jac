impl EdgeActions(
    onSave: Callable[[], any] = None,
    onCancel: Callable[[], any] = None,
    onDelete: Callable[[], any] = None,
) -> JsxElement {
    return <div className="flex items-center gap-2 pt-1">
        <Button
            size="sm"
            variant="ghost"
            className="-ml-2 h-7 text-danger hover:text-danger"
            onClick={lambda {
                if onDelete {
                    launch(onDelete());
                }
            }}
        >
                Delete arrow
            </Button>
        <Button
            size="sm"
            variant="ghost"
            className="ml-auto h-7"
            onClick={lambda {
                if onCancel {
                    launch(onCancel());
                }
            }}
        >
                Cancel
            </Button>
        <Button
            size="sm"
            className="h-7"
            onClick={lambda {
                if onSave {
                    launch(onSave());
                }
            }}
        >
                Save
            </Button>
    </div>;
}
