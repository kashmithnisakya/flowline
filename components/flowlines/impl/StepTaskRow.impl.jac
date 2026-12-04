impl StepTaskRow(task: TaskRow, today: str, onOpen: Callable[[str], any] = None) -> JsxElement {
    return <button
        type="button"
        className="-mx-2 flex min-h-9 w-[calc(100%+1rem)] items-center gap-2.5 rounded-md px-2 py-1.5 text-left transition-colors duration-150 hover:bg-bg-hover focus-visible:bg-bg-hover"
        onClick={lambda {
            if onOpen {
                launch(onOpen(task.id));
            }
        }}
    >
        <span className="min-w-0 flex-1 text-[13px] leading-5">{task.title}</span>
        {
            if task.priority {
                <PriorityIcon key="prio" priority={task.priority} />
            }
        }
        {
            if len(task.assignee_names) > 0 {
                <AvatarStack key="who" names={task.assignee_names} />
            }
        }
        {
            if task.due_date {
                <span
                    key="due"
                    className={"num shrink-0 text-xs whitespace-nowrap " + DUE_TINT[dueTone(task.due_date, task.status, today)]}
                    title={"Due " + prettyDay(task.due_date)}
                >{dueLabel(task.due_date, task.status, today)}</span>
            }
        }
    </button>;
}
