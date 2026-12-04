impl StepTasksPanel(
    step: StepView,
    tasks: list[TaskRow],
    loading: bool,
    scope: str,
    className: str = "",
    place: str = "",
    total: int = 0,
    hasMore: bool = False,
    loadingMore: bool = False,
    closable: bool = True,
    onMore: Callable[[], any] = None,
    onOpenTask: Callable[[str], any] = None,
    onEdit: Callable[[], any] = None,
    onClose: Callable[[], any] = None,
) -> JsxElement {
    count = total if total > len(tasks) else len(tasks);
    return <aside
        aria-label={step.name}
        data-panel="step-tasks"
        className={"pointer-events-auto flex max-h-full min-h-0 flex-col bg-card " + className}
        onClick={lambda (e: MouseEvent) { e.stopPropagation(); }}
    >
        <StepSheetHead step={step} place={place} closable={closable} onClose={onClose} />
        <div className="flex min-h-0 flex-1 flex-col gap-5 overflow-y-auto px-5 pt-4 pb-6">
            {
                if step.blurb {
                    <p key="blurb" className="text-[13px] text-text-secondary">{step.blurb}</p>
                }
            }
            <StepTaskList
                tasks={tasks}
                count={count}
                loading={loading}
                scope={scope}
                today={todayIso()}
                hasMore={hasMore}
                loadingMore={loadingMore}
                onMore={onMore}
                onOpenTask={onOpenTask}
            />
            {
                if len(step.ai) > 0 {
                    <StepAiCard key="ai" names={step.ai} />
                }
            }
            <StepFacts step={step} />
        </div>
        <div className="flex shrink-0 items-center gap-2 border-t px-5 py-3">
            <Link
                to="/board"
                className="text-[13px] font-medium underline decoration-border-strong underline-offset-[3px] hover:decoration-current"
            >
                    Open on Board
                </Link>
            {
                if onEdit {
                    <Button
                        key="edit"
                        variant="outline"
                        size="sm"
                        className="ml-auto"
                        onClick={lambda { onEdit() }}
                    >
                        Edit step
                    </Button>
                }
            }
        </div>
    </aside>;
}
