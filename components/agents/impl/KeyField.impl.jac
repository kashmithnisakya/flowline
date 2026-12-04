impl KeyField(
    provider: str, secretsReady: bool, busy: bool, onSave: Callable[[str], any]
) -> JsxElement {
    has apiKey: str = "";
    return <div className="flex flex-wrap items-end gap-2">
        <div className="grid min-w-[220px] flex-1 gap-2">
            <Label htmlFor={"key-" + provider}>API key</Label>
            <Input
                id={"key-" + provider}
                type="password"
                autoComplete="off"
                disabled={not secretsReady}
                placeholder="Paste your key"
                value={apiKey}
                onChange={lambda (e: any) { apiKey = e.target.value; }}
            />
        </div>
        <Button
            disabled={busy or not secretsReady or apiKey == ""}
            onClick={lambda {
                launch(onSave(apiKey));
                apiKey = "";
            }}
        >{
                if busy {
                    <Spinner key="sp" />
                }
            }
                Save key
            </Button>
    </div>;
}
