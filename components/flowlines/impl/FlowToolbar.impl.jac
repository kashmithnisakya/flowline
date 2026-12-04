impl FlowToolbar(
    editing: bool = False,
    narrow: bool = False,
    showList: bool = False,
    phoneView: str = "list",
    lineView: str = "flow",
    zoom: float = 1.0,
    pending: bool = False,
    busy: bool = False,
    onMode: Callable[[str], any] = None,
    onPhoneView: Callable[[str], any] = None,
    onView: Callable[[str], any] = None,
    onZoom: Callable[[int], any] = None,
    onActual: Callable[[], any] = None,
    onFit: Callable[[], any] = None,
    onTemplates: Callable[[], any] = None,
    onAdd: Callable[[], any] = None,
    onRename: Callable[[], any] = None,
    onWipe: Callable[[], any] = None,
) -> JsxElement {
    return <div className={"toolbar min-w-0" + (" pointer-events-none" if pending else "")}>
        <ViewSwitches
            editing={editing}
            narrow={narrow}
            showList={showList}
            phoneView={phoneView}
            lineView={lineView}
            onMode={onMode}
            onPhoneView={onPhoneView}
            onView={onView}
        />
        <span className="meta hidden min-w-0 md:inline">{HINT_EDIT if editing else HINT_VIEW}</span>
        <div className="ml-auto flex flex-wrap items-center gap-1.5">
            {
                if editing {
                    <EditActions
                        key="edit"
                        disabled={busy}
                        onAdd={onAdd}
                        onRename={onRename}
                        onWipe={onWipe}
                    />
                }
            }
            <Button
                variant="ghost"
                size="sm"
                className="h-[30px]"
                disabled={pending}
                onClick={lambda {
                    if onTemplates {
                        launch(onTemplates());
                    }
                }}
            >
                    Templates
                </Button>
            {
                if not showList {
                    <ZoomControls
                        key="zoom"
                        zoom={zoom}
                        pending={pending}
                        onOut={lambda {
                            if onZoom {
                                launch(onZoom(-1));
                            }
                        }}
                        onIn={lambda {
                            if onZoom {
                                launch(onZoom(1));
                            }
                        }}
                        onActual={onActual}
                        onFit={onFit}
                    />
                }
            }
        </div>
    </div>;
}
