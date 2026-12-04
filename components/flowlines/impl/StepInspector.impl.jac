impl StepInspector(
    step: StepView,
    place: str = "",
    steps: list[StepView] = [],
    form: dict[str, str] = {},
    roleOptions: list[str] = [],
    connecting: bool = False,
    saving: bool = False,
    confirmingDelete: bool = False,
    onField: Callable[[str, str], any] = None,
    onNameCommit: Callable[[], any] = None,
    onConnect: Callable[[], any] = None,
    onCancelConnect: Callable[[], any] = None,
    onDelete: Callable[[], any] = None,
    onUnlink: Callable[[str, str], any] = None,
    onRule: Callable[[str, bool], any] = None,
    onClose: Callable[[], any] = None,
) -> JsxElement {
    return <aside aria-label={step.name} className="flex min-h-0 flex-1 flex-col">
        <StepSheetHead step={step} place={place} onClose={onClose} />
        <div className="flex min-h-0 flex-1 flex-col gap-5 overflow-y-auto px-5 pt-4 pb-6">
            <StepPeek step={step} />
            {
                if len(step.ai) > 0 {
                    <StepAiCard key="ai" names={step.ai} />
                }
            }
            <StepSettings
                form={form}
                roleOptions={roleOptions}
                onField={onField}
                onNameCommit={onNameCommit}
            />
            <StepRules needsDue={step.needs_due_date} needsPr={step.needs_pr} onRule={onRule} />
            <StepLinks step={step} steps={steps} onUnlink={onUnlink} />
        </div>
        <div className="flex shrink-0 items-center gap-2 border-t px-5 py-3">
            <Button
                size="sm"
                variant={"destructive" if confirmingDelete else "ghost"}
                className={"" if confirmingDelete else "-ml-2 text-danger hover:text-danger"}
                disabled={saving}
                onClick={lambda {
                    if onDelete {
                        launch(onDelete());
                    }
                }}
            >
                {
                    if saving and confirmingDelete {
                        <Spinner key="sp" />
                    }
                }
                {"Click again to delete" if confirmingDelete else "Delete step"}
            </Button>
            <Button
                size="sm"
                variant="outline"
                className="ml-auto"
                onClick={lambda {
                    if connecting {
                        if onCancelConnect {
                            launch(onCancelConnect());
                        }
                    } elif onConnect {
                        launch(onConnect());
                    }
                }}
            >{"Cancel connect" if connecting else "Connect to a step"}</Button>
        </div>
    </aside>;
}
