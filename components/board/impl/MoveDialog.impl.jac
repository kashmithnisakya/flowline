impl MoveDialog(
    open: bool,
    status: str,
    kind: str = "handoff",
    taskTitle: str,
    members: list[MemberView],
    form: dict[str, str],
    saving: bool,
    onField: Callable[[str, str], any],
    onOpenChange: Callable[[bool], any],
    onSave: Callable[[], any],
    taskId: str = "",
) -> JsxElement {
    has focusId: str = "";

    can with taskId entry {
        if taskId {
            focusId = taskId;
        }
    }

    isReview = kind == "handoff";

    return <Dialog open={open} onOpenChange={onOpenChange}>
        <DialogContent
            className="sm:max-w-md"
            onCloseAutoFocus={lambda (e: Event) {
                card: any = document.querySelector('[data-task-row="' + focusId + '"], [data-task-card="' + focusId + '"]');
                if focusId and card {
                    e.preventDefault();
                    card.focus({"preventScroll": True});
                }
            }}
        >
            <DialogHeader>
                <div className="flex items-start gap-3">
                    <span
                        className={"mt-0.5 shrink-0 " + ("text-subtle" if isReview else "text-destructive")}
                    ><KindGlyph kind={"handoff" if isReview else "blocked"} size={16} /></span>
                    <div className="grid gap-1.5 text-left">
                        <DialogTitle>
                            {"Review handoff" if isReview else ("Moved to " + status)}
                        </DialogTitle>
                        <DialogDescription>
                                "{taskTitle}" landed in {status}. All of this is optional.
                            </DialogDescription>
                    </div>
                </div>
            </DialogHeader>
            <div className="grid gap-4 py-2">
                {
                    if isReview {
                        <div key="review" className="grid gap-4">
                            <div className="grid gap-1.5">
                                <Label>Reviewer</Label>
                                <Select
                                    value={form["reviewer"]}
                                    onValueChange={lambda (v: str) { onField("reviewer", v) }}
                                >
                                    <SelectTrigger className="w-full">
                                        <SelectValue placeholder="Who reviews it?" />
                                    </SelectTrigger>
                                    <SelectContent>
                                        <SelectItem value="none">
                                            No reviewer
                                        </SelectItem>
                                        {
                                            for m in members {
                                                <SelectItem key={m.id} value={m.id}>
                                                    {m.name}
                                                </SelectItem>
                                            }
                                        }
                                    </SelectContent>
                                </Select>
                            </div>
                            <div className="grid gap-1.5">
                                <Label>Review by</Label>
                                <div>
                                    <DatePicker
                                        value={form["review_due"]}
                                        onChange={lambda (d: str) { onField("review_due", d) }}
                                    />
                                </div>
                            </div>
                            <div className="grid gap-1.5">
                                <Label>PR link</Label>
                                <Input
                                    placeholder="https://github.com/..."
                                    value={form["pr"]}
                                    onChange={lambda (e: any) { onField("pr", e.target.value) }}
                                />
                            </div>
                        </div>
                    } else {
                        <div key="note" className="grid gap-1.5">
                            <Label>
                                {"What is blocking it?"
                                    if status == "Blocked"
                                    else "What needs to change?"}
                            </Label>
                            <Textarea
                                value={form["note"]}
                                onChange={lambda (e: any) { onField("note", e.target.value) }}
                            />
                        </div>
                    }
                }
            </div>
            <DialogFooter>
                <Button variant="outline" onClick={lambda { onOpenChange(False) }}>
                        Skip
                    </Button>
                <Button onClick={onSave} disabled={saving}>
                    {
                        if saving {
                            <Spinner key="sp" />
                        }
                    }
                    {"Saving…" if saving else "Save"}
                </Button>
            </DialogFooter>
        </DialogContent>
    </Dialog>;
}
