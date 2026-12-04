impl Table(**props: any) -> JsxElement {
    attrs: dict[str, any] = {**props};
    return <div data-slot="table-container" className="relative w-full overflow-x-auto">
        <table
            {...attrs}
            data-slot="table"
            className={cn("w-full caption-bottom text-sm", props.get("className"))}
        />
    </div>;
}

impl TableHeader(**props: any) -> JsxElement {
    attrs: dict[str, any] = {**props};
    return <thead
        {...attrs}
        data-slot="table-header"
        className={cn("[&_tr]:border-b", props.get("className"))}
    />;
}

impl TableBody(**props: any) -> JsxElement {
    attrs: dict[str, any] = {**props};
    return <tbody
        {...attrs}
        data-slot="table-body"
        className={cn("[&_tr:last-child]:border-0", props.get("className"))}
    />;
}

impl TableFooter(**props: any) -> JsxElement {
    attrs: dict[str, any] = {**props};
    return <tfoot
        {...attrs}
        data-slot="table-footer"
        className={cn("bg-muted/50 border-t font-medium [&>tr]:last:border-b-0", props.get("className"))}
    />;
}

impl TableRow(**props: any) -> JsxElement {
    attrs: dict[str, any] = {**props};
    return <tr
        {...attrs}
        data-slot="table-row"
        className={cn("hover:bg-muted/50 data-[state=selected]:bg-muted border-b transition-colors", props.get("className"))}
    />;
}

impl TableHead(**props: any) -> JsxElement {
    attrs: dict[str, any] = {**props};
    return <th
        {...attrs}
        data-slot="table-head"
        className={cn("text-foreground h-10 px-2 text-left align-middle font-medium whitespace-nowrap [&:has([role=checkbox])]:pr-0", props.get("className"))}
    />;
}

impl TableCell(**props: any) -> JsxElement {
    attrs: dict[str, any] = {**props};
    return <td
        {...attrs}
        data-slot="table-cell"
        className={cn("p-2 align-middle whitespace-nowrap [&:has([role=checkbox])]:pr-0", props.get("className"))}
    />;
}

impl TableCaption(**props: any) -> JsxElement {
    attrs: dict[str, any] = {**props};
    return <caption
        {...attrs}
        data-slot="table-caption"
        className={cn("text-muted-foreground mt-4 text-sm", props.get("className"))}
    />;
}
