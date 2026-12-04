impl ConfirmDialog(
    open: bool,
    title: str,
    body: str,
    confirmLabel: str,
    busy: bool,
    onConfirm: Callable[[], any],
    onOpenChange: Callable[[bool], any],
) -> JsxElement {
    return <Dialog open={open} onOpenChange={onOpenChange}>
        <DialogContent className="bg-card p-5 sm:max-w-md" showCloseButton={False}>
            <DialogHeader>
                <DialogTitle className="section-title">{title}</DialogTitle>
                <DialogDescription className="leading-relaxed">{body}</DialogDescription>
            </DialogHeader>
            <DialogFooter className="mx-0 mb-0 mt-1 border-t-0 bg-transparent p-0">
                <Button variant="outline" onClick={lambda { onOpenChange(False) }} disabled={busy}>
                        Cancel
                    </Button>
                <Button variant="destructive" onClick={onConfirm} disabled={busy}>
                    {
                        if busy {
                            <Spinner key="sp" />
                        }
                    }
                    {confirmLabel}
                </Button>
            </DialogFooter>
        </DialogContent>
    </Dialog>;
}
