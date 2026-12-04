impl CustomFields(
    baseUrl: str, model: str, onBase: Callable[[str], any], onModel: Callable[[str], any]
) -> JsxElement {
    return <div className="grid gap-3 sm:grid-cols-2">
        <div className="grid gap-2">
            <Label htmlFor="prov-base">Base URL</Label>
            <Input
                id="prov-base"
                placeholder="https://llm.example.com/v1"
                value={baseUrl}
                onChange={lambda (e: any) { onBase(e.target.value) }}
            />
        </div>
        <div className="grid gap-2">
            <Label htmlFor="prov-model">Model name</Label>
            <Input
                id="prov-model"
                placeholder="my-model"
                value={model}
                onChange={lambda (e: any) { onModel(e.target.value) }}
            />
        </div>
    </div>;
}
