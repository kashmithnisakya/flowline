impl SheetFooter(
    switchLabel: str,
    canSave: bool,
    saving: bool,
    onSwitch: Callable[[bool], any],
    onStay: Callable[[], any],
    onDiscard: Callable[[], any],
    onSave: Callable[[], any],
) -> JsxElement {
    if switchLabel {
        return <div role="group" aria-label="Unsaved changes" className={"grid gap-2 " + FOOT}>
            <p id="task-switch-note" className="text-[13px]">
                <span className="font-semibold">Unsaved changes.</span>
                {" Save or discard them to open " + switchLabel + "."}
            </p>
            <div className="flex flex-wrap items-center gap-2">
                <Button
                    variant="ghost"
                    className="-ml-2"
                    data-switch-stay="true"
                    onClick={lambda {
                        if onStay {
                            launch(onStay());
                        }
                    }}
                >
                        Keep editing
                    </Button>
                <div className="ml-auto flex gap-2">
                    <Button
                        variant="outline"
                        disabled={saving}
                        onClick={lambda {
                            if onSwitch {
                                launch(onSwitch(False));
                            }
                        }}
                    >
                            Discard
                        </Button>
                    <Button
                        data-switch-save="true"
                        aria-describedby="task-switch-note"
                        disabled={not canSave}
                        onClick={lambda {
                            if onSwitch and canSave {
                                launch(onSwitch(True));
                            }
                        }}
                    >
                        {
                            if saving {
                                <Spinner key="sp" />
                            }
                        }
                        {"Saving…" if saving else "Save and open"}
                    </Button>
                </div>
            </div>
        </div>;
    }
    return <div className={"flex items-center gap-2 " + FOOT}>
        <span className="text-[12.5px] text-text-tertiary">Unsaved changes</span>
        <div className="ml-auto flex gap-2">
            <Button variant="ghost" onClick={lambda { onDiscard() }}>
                    Discard
                </Button>
            <Button disabled={not canSave} onClick={lambda { onSave() }}>
                {
                    if saving {
                        <Spinner key="sp" />
                    }
                }
                {"Saving…" if saving else "Save"}
            </Button>
        </div>
    </div>;
}
