impl EdgeGithub(
    form: dict[str, str],
    onField: Callable[[str, str], any] = None,
    onSave: Callable[[], any] = None,
) -> JsxElement {
    named = (form["github_label"] or "").strip();
    trigger = form["trigger"] or "";
    moves = triggerNote(trigger, named or "…");
    said = ("The task " + moves + ". " if moves else "")
        + ("Moving work across adds it on GitHub for repos that write labels." if named else "");
    return <>
        <div className="flex flex-col gap-1.5">
            <label className="text-[13px] font-medium" htmlFor="edge-github-label">
                    GitHub label
                </label>
            <Input
                id="edge-github-label"
                value={form["github_label"] or ""}
                placeholder="e.g. ready-to-review"
                className="h-8 text-[13px]"
                onChange={lambda (e: any) {
                    if onField {
                        launch(onField("github_label", e.target.value));
                    }
                }}
                onKeyDown={lambda (e: any) {
                    if e.key == "Enter" and onSave {
                        launch(onSave());
                    }
                }}
            />
        </div>
        <label htmlFor="edge-keep-label" className="flex items-center gap-2 text-[13px]"><Switch
                id="edge-keep-label"
                checked={form["keep_label"] == "yes"}
                disabled={not named}
                onCheckedChange={lambda (on: bool) {
                    if onField {
                        launch(onField("keep_label", "yes" if on else ""));
                    }
                }}
            />
                Keep the label after the task leaves
            </label>
        {
            if said {
                <p key="note" className="meta">{said}</p>
            }
        }
    </>;
}
