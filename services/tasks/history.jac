glob SORT_FIELDS: dict[str, str] = {
    "title": "title_key",
    "category": "category_key",
    "priority": "priority_rank",
    "estimate": "estimate",
    "due": "due_key",
    "created": "created_at",
    "updated": "updated_at",
};

glob NUMBER_FIELDS: list[str] = ["estimate", "sort_order", "priority_rank"];

obj QPred {
    has field: str,
        op: str,
        value: str = "",
        number: float = 0.0;
}

obj HistoryBase {
    has via: str,
        preds: list[QPred],
        member: Member | None = None,
        project: Project | None = None,
        box: Projects | None = None;
}

obj Column {
    has key: str,
        parts: list[list[QPred]];
}

def text_of(t: Task, field: str) -> str;
def number_of(t: Task, field: str) -> float;
def meets(t: Task, preds: list[QPred]) -> bool;
def base_tasks(base: HistoryBase) -> list[Task];
def part_rows(base: HistoryBase, extra: list[QPred]) -> list[Task];
def part_count(base: HistoryBase, extra: list[QPred]) -> int;
def parts_count(base: HistoryBase, parts: list[list[QPred]]) -> int;
def by_field(rows: list[Task], field: str, desc: bool);
def sorted_window(
    base: HistoryBase, parts: list[list[QPred]], field: str, desc: bool, start: int, end: int
) -> list[Task];
def board_columns(holder: Root) -> list[Column];
def column_window(
    base: HistoryBase, columns: list[Column], desc: bool, start: int, end: int
) -> list[Task];
