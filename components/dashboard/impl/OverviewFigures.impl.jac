impl OverviewFigures(figures: list[dict[str, any]], placeholder: bool = False) -> JsxElement {
    cells = [{"label": l, "value": "", "alarm": False} for l in FIGURE_LABELS]
        if placeholder
        else figures;
    return <dl
        className="surface grid grid-cols-2 rounded-xl @min-[36rem]:grid-cols-4"
        aria-busy={placeholder}
    >
        {
            for (i, c) in enumerate(cells) {
                <div key={c["label"]} className={"border-border-subtle px-4 py-3.5 " + RULES[i]}>
                    <dt className="meta">{c["label"]}</dt>
                    <dd
                        className={"page-title num text-[26px] " + ("text-danger" if c["alarm"] else "")}
                    >{c["value"] or <Skeleton className="my-1.5 h-5 w-10" />}</dd>
                </div>
            }
        }
    </dl>;
}
