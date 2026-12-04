impl Button(**props: any) -> JsxElement {
    variant = props.get("variant") or "default";
    size = props.get("size") or "default";
    asChild = props.get("asChild") or False;

    restProps: dict[str, any] = {};
    for key in Object.keys(props) {
        if key not in _buttonExcludeKeys {
            restProps[key] = props[key];
        }
    }

    computedClass = cn(
        _buttonVariants.call(
            None, {"variant": variant, "size": size, "className": props.get("className")}
        ),
    );

    if asChild {
        return <Slot.Root
            data-slot="button"
            data-variant={variant}
            data-size={size}
            className={computedClass}
            {...restProps}
        >{props.get("children")}</Slot.Root>;
    }

    return <button
        data-slot="button"
        data-variant={variant}
        data-size={size}
        className={computedClass}
        {...restProps}
    >{props.get("children")}</button>;
}

impl buttonVariants -> any {
    return _buttonVariants;
}
