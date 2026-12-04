impl ViewSwitches(
    editing: bool = False,
    narrow: bool = False,
    showList: bool = False,
    phoneView: str = "list",
    lineView: str = "flow",
    onMode: Callable[[str], any] = None,
    onPhoneView: Callable[[str], any] = None,
    onView: Callable[[str], any] = None,
) -> JsxElement {
    return <>
        <Segmented
            label="Mode"
            options={MODES}
            value={"edit" if editing else "view"}
            onChange={onMode}
        />
        {
            if narrow and not editing {
                <Segmented
                    key="phoneview"
                    label="Show"
                    options={PHONE_VIEWS}
                    value={phoneView}
                    onChange={onPhoneView}
                />
            }
        }
        {
            if not editing and not showList {
                <Segmented
                    key="layout"
                    label="Layout"
                    options={LAYOUTS}
                    value={lineView}
                    onChange={onView}
                />
            }
        }
    </>;
}
