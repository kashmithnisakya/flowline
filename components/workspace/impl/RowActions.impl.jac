impl RowActions(
    label: str,
    onEdit: Callable[[], any],
    onDanger: Callable[[], any],
    editLabel: str = "Edit",
    dangerLabel: str = "Archive",
) -> JsxElement {
    return <DropdownMenu modal={False}>
        <DropdownMenuTrigger asChild={True}>
            <Button
                variant="ghost"
                size="icon-sm"
                aria-label={label}
                className="size-10 text-subtle hover:text-foreground aria-expanded:text-foreground md:size-7"
            ><IconMore /></Button>
        </DropdownMenuTrigger>
        <DropdownMenuContent align="end" className="w-44 p-1.5">
            <DropdownMenuItem className="px-2 py-1.5 text-[13px]" onSelect={lambda { onEdit() }}>
                {editLabel}
            </DropdownMenuItem>
            <DropdownMenuSeparator />
            <DropdownMenuItem
                variant="destructive"
                className="px-2 py-1.5 text-[13px]"
                onSelect={lambda { onDanger() }}
            >{dangerLabel + "…"}</DropdownMenuItem>
        </DropdownMenuContent>
    </DropdownMenu>;
}
