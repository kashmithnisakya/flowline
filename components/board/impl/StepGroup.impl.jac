impl StepGroup(
    columnKey: str,
    label: str,
    kind: str,
    color: str,
    tasks: list[TaskRow],
    open: bool,
    overdue: int,
    today: str,
    selectedId: str,
    doneKey: str,
    route: dict[str, any],
    onToggle: Callable[[], any],
    onOpen: Callable[[TaskRow], any],
    onMove: Callable[[TaskRow, str], any],
    onDropTask: Callable[[str, str], any],
    onDropBeside: Callable[[str, str, bool], any],
    onAdd: Callable[[str], any] | None = None,
    empty: str = "No tasks yet",
    footer: any = None,
    owner: str = "",
    ai: list[str] = [],
    proposal: any = None,
) -> JsxElement {
    has dragOver: bool = False;

    def drop(e: DragEvent) {
        e.preventDefault();
        dragOver = False;
        dt = e.dataTransfer;
        if dt and dt.getData(DRAG_TYPE) {
            launch(onDropTask(dt.getData(DRAG_TYPE), columnKey));
        }
    }

    def leave(e: DragEvent) {
        ct: any = e.currentTarget;
        if not ct.contains(e.relatedTarget) {
            dragOver = False;
        }
    }

    return <section
        data-step={columnKey}
        aria-label={label}
        className={"group/step flex scroll-mt-20 flex-col gap-1 transition-colors" + (" bg-accent/50" if dragOver else "")}
        onDragOver={lambda (e: DragEvent) {
            e.preventDefault();
            dragOver = True;
        }}
        onDragLeave={leave}
        onDrop={drop}
    >
        <StepHeader
            label={label}
            color={color}
            kind={kind}
            count={len(tasks)}
            overdue={overdue}
            open={open}
            onToggle={onToggle}
            onAdd={(lambda { onAdd(columnKey) }) if onAdd else None}
            owner={owner}
            ai={ai}
        />
        {
            if open {
                <div key="rows" className="flex flex-col divide-y divide-border/55">
                    {proposal}
                    {
                        for t in tasks {
                            <TaskLine
                                key={t.id}
                                task={t}
                                today={today}
                                color={color}
                                kind={kind}
                                selected={t.id == selectedId}
                                columnKey={columnKey}
                                doneKey={doneKey}
                                route={route}
                                onOpen={onOpen}
                                onMove={onMove}
                                onDropBeside={onDropBeside}
                            />
                        }
                    }
                    {
                        if len(tasks) == 0 and not proposal {
                            <p key="empty" className="py-3 pl-8 text-[13px] text-subtle">{empty}</p>
                        }
                    }
                    {footer}
                </div>
            }
        }
    </section>;
}
