impl AgentDialog(
    open: bool,
    editing: bool,
    step: int,
    draft: dict[str, any],
    roles: list[RoleView],
    steps: list[StepView],
    projects: list[Project],
    models: list[list[str]],
    saving: bool,
    handlers: dict[str, any],
) -> JsxElement {
    last = step == 4;
    blocked = (step == 0 and draft["role_id"] == "") or saving;
    return <Dialog open={open} onOpenChange={handlers["onOpenChange"]}>
        <DialogContent className="bg-popover sm:max-w-2xl">
            <DialogHeader>
                <DialogTitle className="flex items-center gap-2">
                    <AiMark />
                    {"Edit agent" if editing else "Create agent"}
                </DialogTitle>
                <DialogDescription>
                    {"Step " + str(step + 1) + " of 5: " + STEP_NAMES[step]}
                </DialogDescription>
            </DialogHeader>
            <div className="min-h-[260px] py-1">
                <AgentSteps
                    step={step}
                    editing={editing}
                    draft={draft}
                    roles={roles}
                    steps={steps}
                    projects={projects}
                    models={models}
                    handlers={handlers}
                />
            </div>
            <DialogFooter className="items-center sm:justify-between">
                <Button
                    type="button"
                    variant="ghost"
                    disabled={saving}
                    onClick={lambda { handlers["onBack"]() }}
                >{"Back" if step > 0 else "Cancel"}</Button>
                <Button type="button" disabled={blocked} onClick={lambda { handlers["onNext"]() }}>
                    {
                        if saving {
                            <Spinner key="sp" />
                        }
                    }
                    {("Saving…" if saving else ("Save agent" if editing else "Create agent"))
                        if last
                        else "Next"}
                </Button>
            </DialogFooter>
        </DialogContent>
    </Dialog>;
}
