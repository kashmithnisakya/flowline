glob HISTORY_RANGES: list[list[str]] = [
    ["8", "Last 8 weeks"],
    ["12", "Last 12 weeks"],
    ["26", "Last 26 weeks"],
];

def:pub HistoryFilters(
    projects: list[list[str]], project: str, weeks: str, onProject: any, onWeeks: any
) -> JsxElement;
