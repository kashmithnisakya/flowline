impl Arrow -> JsxElement {
    return <svg width={14} height={14} viewBox="0 0 16 16" aria-hidden="true">
        <path
            d="M3 8h9.5M9 4.5 12.5 8 9 11.5"
            fill="none"
            stroke="currentColor"
            strokeWidth={1.6}
            strokeLinecap="round"
            strokeLinejoin="round"
        />
    </svg>;
}

impl RowMove(
    task: TaskRow,
    open: bool,
    onOpenChange: Callable[[bool], any],
    columnKey: str,
    route: dict[str, any],
    onMove: Callable[[TaskRow, str], any],
) -> JsxElement {
    def refocus {
        tid = task.id;
        window.setTimeout(
            lambda {
                el: any = document.querySelector('[data-task-row="' + tid + '"]');
                if el {
                    el.focus({"preventScroll": True});
                }
            },
            0,
        );
    }

    if open {
        return <MoveMenu
            open={True}
            onOpenChange={onOpenChange}
            current={columnKey}
            keys={route["keys"]}
            labels={route["labels"]}
            colors={route["colors"]}
            steps={route["steps"]}
            onPick={lambda (k: str) { onMove(task, k) }}
            triggerClass={TRIGGER}
            align="end"
            onClosed={refocus}
        />;
    }
    return <button
        type="button"
        tabIndex={-1}
        aria-haspopup="menu"
        aria-expanded="false"
        aria-label="Move to another step"
        className={TRIGGER}
        onClick={lambda (e: MouseEvent) {
            e.stopPropagation();
            launch(onOpenChange(True));
        }}
        onKeyDown={lambda (e: KeyboardEvent) { e.stopPropagation(); }}
    ><Arrow /></button>;
}
