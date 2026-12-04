impl WipeDialog(
    open: bool,
    summary: str,
    wiping: bool = False,
    forTemplate: bool = False,
    onCancel: Callable[[], any] = None,
    onConfirm: Callable[[], any] = None,
) -> JsxElement {
    return <Dialog
        open={open}
        onOpenChange={lambda (o: bool) {
            if not o and not wiping and onCancel {
                launch(onCancel());
            }
        }}
    >
        <DialogContent className="bg-card sm:max-w-md">
            <DialogHeader>
                <DialogTitle>
                    {"Start from a template?" if forTemplate else "Delete this flow line?"}
                </DialogTitle>
                <DialogDescription>
                    {(
                        "A template starts a new flow line, so this one goes first. "
                            if forTemplate
                            else ""
                    )
                        + summary}
                </DialogDescription>
            </DialogHeader>
            <p className="text-sm text-muted-foreground">
                    Tasks keep their status and land by kind on whatever you design next. Roles and the flow line name stay. You start again from the template picker.
                </p>
            <DialogFooter>
                <Button
                    variant="outline"
                    disabled={wiping}
                    onClick={lambda {
                        if onCancel {
                            launch(onCancel());
                        }
                    }}
                >
                        Cancel
                    </Button>
                <Button
                    variant="destructive"
                    disabled={wiping}
                    onClick={lambda {
                        if onConfirm {
                            launch(onConfirm());
                        }
                    }}
                >
                    {
                        if wiping {
                            <Spinner key="sp" />
                        }
                    }
                    {"Deleting" if wiping else "Delete flow line"}
                </Button>
            </DialogFooter>
        </DialogContent>
    </Dialog>;
}
