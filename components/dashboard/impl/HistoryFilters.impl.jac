impl HistoryFilters(
    projects: list[list[str]], project: str, weeks: str, onProject: any, onWeeks: any
) -> JsxElement {
    return <div className="flex gap-2 max-sm:w-full">
        <Select value={project} onValueChange={lambda (v: str) { onProject(v) }}>
            <SelectTrigger
                className="h-8 w-44 max-sm:w-auto max-sm:flex-1"
                size="sm"
                aria-label="Chart project"
            ><SelectValue /></SelectTrigger>
            <SelectContent>
                <SelectItem value="all">All projects</SelectItem>
                {
                    for p in projects {
                        <SelectItem key={p[0]} value={p[0]}>{p[1]}</SelectItem>
                    }
                }
            </SelectContent>
        </Select>
        <Select value={weeks} onValueChange={lambda (v: str) { onWeeks(v) }}>
            <SelectTrigger
                className="h-8 w-40 max-sm:w-auto max-sm:flex-1"
                size="sm"
                aria-label="Chart range"
            ><SelectValue /></SelectTrigger>
            <SelectContent>
                {
                    for r in HISTORY_RANGES {
                        <SelectItem key={r[0]} value={r[0]}>{r[1]}</SelectItem>
                    }
                }
            </SelectContent>
        </Select>
    </div>;
}
