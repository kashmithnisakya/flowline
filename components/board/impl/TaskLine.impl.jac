impl TaskLine(
    task: TaskRow,
    today: str,
    color: str,
    kind: str,
    selected: bool,
    columnKey: str,
    doneKey: str,
    route: dict[str, any],
    onOpen: Callable[[TaskRow], any],
    onMove: Callable[[TaskRow, str], any],
    onDropBeside: Callable[[str, str, bool], any],
) -> JsxElement {
    has moveOpen: bool = False;

    return <RowShell
        taskId={task.id}
        onOpen={lambda { onOpen(task) }}
        onMoveKey={lambda { moveOpen = True; }}
        onDropBeside={onDropBeside}
        className={"relative flex cursor-pointer flex-col gap-1 rounded-md py-2 pr-11 pl-2 outline-none select-none hover:bg-bg-hover focus-visible:ring-2 focus-visible:ring-focus-ring focus-visible:-outline-offset-2 lg:grid lg:h-10 lg:items-center lg:gap-x-3 lg:py-0 lg:pr-2 " + ROW_COLUMNS + (" bg-bg-selected" if selected else "")}
    >
        <TaskTitle task={task} color={color} kind={kind} alert={alertLine(task, today)} />
        <TaskMetaLine task={task} today={today} />
        <span className="hidden lg:contents"><TaskCells task={task} today={today} /></span>
        <span className="absolute top-1.5 right-1.5 lg:static lg:justify-self-end">
            <RowMove
                task={task}
                open={moveOpen}
                onOpenChange={lambda (o: bool) { moveOpen = o; }}
                columnKey={columnKey}
                route={route}
                onMove={onMove}
            />
        </span>
        {
            if suggestsDone(task) and doneKey {
                <div key="merged" className="pl-5 lg:col-span-full lg:pl-10">
                    <GitHubChip
                        task={task}
                        onMarkDone={lambda (tid: str) { onMove(task, doneKey) }}
                    />
                </div>
            }
        }
    </RowShell>;
}
