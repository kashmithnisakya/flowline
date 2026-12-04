impl Badge(**props: any) -> JsxElement {
    attrs: dict[str, any] = {**props};
    variant = props.get("variant") or "default";
    asChild = props.get("asChild") or False;

    variantsFn = _badgeVariants;
    computedClass = cn(variantsFn.call(None, {"variant": variant}), props.get("className"));

    if asChild {
        return <Slot.Root
            {...props}
            data-slot="badge"
            data-variant={variant}
            className={computedClass}
        />;
    }

    return <span {...attrs} data-slot="badge" data-variant={variant} className={computedClass} />;
}

impl badgeVariants -> any {
    return _badgeVariants;
}
