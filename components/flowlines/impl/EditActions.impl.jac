impl EditActions(
    disabled: bool = False,
    onAdd: Callable[[], any] = None,
    onRename: Callable[[], any] = None,
    onWipe: Callable[[], any] = None,
) -> JsxElement {
    return <>
        <Button
            variant="outline"
            size="sm"
            className="h-[30px]"
            disabled={disabled}
            onClick={lambda {
                if onAdd {
                    launch(onAdd());
                }
            }}
        ><svg
                width={14}
                height={14}
                viewBox="0 0 16 16"
                fill="none"
                stroke="currentColor"
                strokeWidth={1.7}
                strokeLinecap="round"
                aria-hidden="true"
            ><path d="M8 3v10M3 8h10" /></svg>
                Add step
            </Button>
        <DropdownMenu>
            <DropdownMenuTrigger
                asChild={False}
                aria-label="More flow line actions"
                className="flex size-[30px] items-center justify-center rounded-md text-text-secondary transition-colors outline-none hover:bg-bg-hover hover:text-text-primary focus-visible:ring-2 focus-visible:ring-ring"
            >
                <svg width={16} height={16} viewBox="0 0 16 16" aria-hidden="true">
                    <circle cx={3.5} cy={8} r={1.3} fill="currentColor" />
                    <circle cx={8} cy={8} r={1.3} fill="currentColor" />
                    <circle cx={12.5} cy={8} r={1.3} fill="currentColor" />
                </svg>
            </DropdownMenuTrigger>
            <DropdownMenuContent align="end" className="w-48">
                <DropdownMenuItem
                    onSelect={lambda {
                        if onRename {
                            launch(onRename());
                        }
                    }}
                >
                        Rename flow line
                    </DropdownMenuItem>
                <DropdownMenuSeparator />
                <DropdownMenuItem
                    variant="destructive"
                    onSelect={lambda {
                        if onWipe {
                            launch(onWipe());
                        }
                    }}
                >
                        Delete flow line
                    </DropdownMenuItem>
            </DropdownMenuContent>
        </DropdownMenu>
    </>;
}
