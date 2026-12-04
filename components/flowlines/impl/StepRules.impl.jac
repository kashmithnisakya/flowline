impl StepRules(
    needsDue: bool = False, needsPr: bool = False, onRule: Callable[[str, bool], any] = None
) -> JsxElement {
    held: dict[str, bool] = {"needs_due_date": needsDue, "needs_pr": needsPr};
    return <section aria-label="Entry rules" className="flex flex-col gap-2">
        <h3 className="text-[13px] font-semibold">To enter this step, a task</h3>
        {
            for r in RULES {
                <label
                    key={r["key"]}
                    className="flex items-center gap-2 text-[13px]"
                    htmlFor={"rule-" + r["key"]}
                >
                    <Switch
                        id={"rule-" + r["key"]}
                        checked={held[r["key"]]}
                        onCheckedChange={lambda (on: bool) {
                            if onRule {
                                launch(onRule(r["key"], bool(on)));
                            }
                        }}
                    />
                    {r["text"]}
                </label>
            }
        }
        <p className="meta">
                Checked on every move here, by hand or by a GitHub trigger.
            </p>
    </section>;
}
