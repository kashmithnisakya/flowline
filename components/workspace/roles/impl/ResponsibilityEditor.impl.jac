impl ResponsibilityEditor(
    open: bool,
    editing: bool,
    title: str,
    form: dict[str, str],
    picked: list[str],
    steps: list[StepView],
    saving: bool,
    onField: Callable[[str, str], any],
    onToggleStep: Callable[[str], any],
    onOpenChange: Callable[[bool], any],
    onSave: Callable[[], any],
    onDelete: Callable[[], any],
) -> JsxElement {
    return <Dialog open={open} onOpenChange={onOpenChange}>
        <DialogContent className="bg-popover sm:max-w-lg">
            <DialogHeader>
                <DialogTitle className="flex items-center gap-2"><AiMark />{title}</DialogTitle>
                <DialogDescription>
                        Runs when a task lands on one of this role's steps with a linked pull request.
                    </DialogDescription>
            </DialogHeader>
            <form
                className="flex flex-col gap-5"
                onSubmit={lambda (e: any) {
                    e.preventDefault();
                    launch(onSave());
                }}
            >
                <ResponsibilityFields
                    form={form}
                    picked={picked}
                    steps={steps}
                    onField={onField}
                    onToggleStep={onToggleStep}
                />
                <DialogFooter className="items-center sm:justify-between">
                    {
                        if editing {
                            <Button
                                key="remove"
                                type="button"
                                variant="destructive"
                                disabled={saving}
                                onClick={lambda { onDelete() }}
                            >
                                Remove
                            </Button>
                        } else {
                            <span key="spacer" />
                        }
                    }
                    <div className="flex gap-2">
                        <Button
                            type="button"
                            variant="ghost"
                            disabled={saving}
                            onClick={lambda { onOpenChange(False) }}
                        >
                                Cancel
                            </Button>
                        <Button type="submit" disabled={saving}>
                            {
                                if saving {
                                    <Spinner key="sp" />
                                }
                            }
                            {"Saving…" if saving else "Save"}
                        </Button>
                    </div>
                </DialogFooter>
            </form>
        </DialogContent>
    </Dialog>;
}
