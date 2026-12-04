impl DeleteAgentDialog(
    agent: AgentView | None, busy: bool, onConfirm: Callable[[], any], onCancel: Callable[[], any]
) -> JsxElement {
    return <ConfirmDialog
        open={agent is not None}
        title={"Delete " + (agent.name if agent else "") + "?"}
        body="Its past runs stay as history. The agent and its canvas are removed."
        confirmLabel="Delete agent"
        busy={busy}
        onConfirm={onConfirm}
        onOpenChange={lambda (o: bool) {
            if not o {
                launch(onCancel());
            }
        }}
    />;
}
