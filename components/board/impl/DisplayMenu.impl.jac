impl DisplayMenu(
    hideDone: bool,
    hideEmpty: bool,
    doneLabel: str,
    onHideDone: Callable[[], any],
    onHideEmpty: Callable[[], any],
    onExpandAll: Callable[[], any],
    onCollapseAll: Callable[[], any],
) -> JsxElement {
    return <DropdownMenu>
        <DropdownMenuTrigger className="toolbar-filter" data-active="false">
                Display
                <Chevron /></DropdownMenuTrigger>
        <DropdownMenuContent align="end" collisionPadding={16} className="w-56">
            <DropdownMenuCheckboxItem
                checked={not hideDone}
                onCheckedChange={lambda { onHideDone() }}
            >{doneLabel}</DropdownMenuCheckboxItem>
            <DropdownMenuCheckboxItem
                checked={hideEmpty}
                onCheckedChange={lambda { onHideEmpty() }}
            >
                    Hide empty groups
                </DropdownMenuCheckboxItem>
            <DropdownMenuSeparator />
            <DropdownMenuItem onClick={lambda { onExpandAll() }}>
                    Expand all groups
                </DropdownMenuItem>
            <DropdownMenuItem onClick={lambda { onCollapseAll() }}>
                    Collapse all groups
                </DropdownMenuItem>
            <DropdownMenuItem onClick={lambda { resetWidths(); }}>
                    Reset column widths
                </DropdownMenuItem>
        </DropdownMenuContent>
    </DropdownMenu>;
}
