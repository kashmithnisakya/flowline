impl plural(n: int, noun: str) -> str {
    return str(n) + " " + noun + ("" if n == 1 else "s");
}

impl FlowTitle(
    lineName: str,
    steps: int = 0,
    transitions: int = 0,
    roles: int = 0,
    renaming: bool = False,
    nameDraft: str = "",
    pending: bool = False,
    onDraft: Callable[[str], any] = None,
    onRename: Callable[[], any] = None,
) -> JsxElement {
    summary = (
        plural(steps, "step") + ", " + plural(transitions, "arrow") + ", " + plural(roles, "role")
    );
    if pending {
        return <Skeleton className="h-3 w-52" />;
    }
    return <span className="flex min-w-0 items-center gap-1.5 text-xs">
        {
            if renaming {
                <Input
                    key="rename"
                    aria-label="Flow line name"
                    className="h-7 w-56 max-w-full text-[13px]"
                    value={nameDraft}
                    autoFocus={True}
                    onChange={lambda (e: any) {
                        if onDraft {
                            launch(onDraft(e.target.value));
                        }
                    }}
                    onBlur={lambda {
                        if onRename {
                            launch(onRename());
                        }
                    }}
                    onKeyDown={lambda (e: KeyboardEvent) {
                        if e.key == "Enter" and onRename {
                            launch(onRename());
                        }
                    }}
                />
            } else {
                <span key="name" className="truncate font-medium text-text-secondary">
                    {lineName}
                </span>
            }
        }
        <span className="meta whitespace-nowrap">{summary}</span>
    </span>;
}
