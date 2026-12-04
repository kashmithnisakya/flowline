impl RoleForm(
    name: str,
    blurb: str,
    submitLabel: str,
    saving: bool,
    onName: Callable[[str], any],
    onBlurb: Callable[[str], any],
    onSubmit: Callable[[], any],
    onCancel: Callable[[], any],
) -> JsxElement {
    return <form
        className="flex flex-wrap items-center gap-2"
        onSubmit={lambda (e: any) {
            e.preventDefault();
            launch(onSubmit());
        }}
    >
        <Input
            className="h-8 w-48"
            placeholder="Role name"
            autoFocus={True}
            value={name}
            onChange={lambda (e: any) { onName(e.target.value) }}
        />
        <Input
            className="h-8 w-64 max-w-full"
            placeholder="What this role does (optional)"
            value={blurb}
            onChange={lambda (e: any) { onBlurb(e.target.value) }}
        />
        <Button type="submit" size="sm" disabled={saving or not name.strip()}>{submitLabel}</Button>
        <Button type="button" size="sm" variant="ghost" onClick={lambda { onCancel() }}>
                Cancel
            </Button>
    </form>;
}
