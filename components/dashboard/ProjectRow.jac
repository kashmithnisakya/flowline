glob PARTS: list[list[str]] = [
    ["done", "var(--series-done)", "Done"],
    ["open", "var(--series-open)", "Open"],
    ["alarm", "var(--series-blocked)", "Overdue or blocked"],
];

def share(part: int, whole: int) -> str;

def:pub ProjectRow(row: dict[str, any]) -> JsxElement;

def:pub ProjectLegend -> JsxElement;
