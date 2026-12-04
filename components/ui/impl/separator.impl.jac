impl Separator(**props: any) -> JsxElement {
    orientation = props.get("orientation") or "horizontal";
    decorative = props.get("decorative");
    if decorative is None {
        decorative = True;
    }
    return <SeparatorPrimitive.Root
        {...props}
        data-slot="separator"
        decorative={decorative}
        orientation={orientation}
        className={cn("bg-border shrink-0 data-horizontal:h-px data-horizontal:w-full data-vertical:w-px data-vertical:self-stretch", props.get("className"))}
    />;
}
