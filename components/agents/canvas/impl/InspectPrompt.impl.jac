impl InspectPrompt(text: str, model: str, onText: Callable[[str], any]) -> JsxElement {
    return <div className="grid gap-2">
        <Label htmlFor="insp-prompt">Prompt</Label>
        <Textarea
            id="insp-prompt"
            rows={7}
            maxLength={AGENT_SETUP["node_text"]}
            className="font-mono text-[12.5px]"
            value={text}
            onChange={lambda (e: any) { onText(e.target.value) }}
        />
        <div className="flex flex-wrap gap-1.5">
            {
                for v in VARS {
                    <button
                        key={v}
                        type="button"
                        className="h-6 rounded-sm border px-1.5 font-mono text-[12px] hover:bg-accent"
                        onClick={lambda { onText(text + (" " if text else "") + v) }}
                    >{v}</button>
                }
            }
        </div>
        <p className="meta">{"Model: " + (model or "none chosen")}</p>
    </div>;
}
