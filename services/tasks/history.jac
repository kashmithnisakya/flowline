import from jaclang.lib.jaclib { GraphQuery, QHop, QPred, QOrder, EdgeDir, refs }

glob SORT_FIELDS: dict[str, str] = {
    "title": "title_key",
    "category": "category_key",
    "priority": "priority_rank",
    "estimate": "estimate",
    "due": "due_key",
    "created": "created_at",
    "updated": "updated_at",
};

obj HistoryBase {
    has origin: list[any],
        via: str,
        preds: list[QPred];
}

obj Column {
    has key: str,
        parts: list[list[QPred]];
}

def task_query(base: HistoryBase, extra: list[QPred], order: list[QOrder]) -> GraphQuery;
def part_count(base: HistoryBase, extra: list[QPred]) -> int;

def parts_count(base: HistoryBase, parts: list[list[QPred]]) -> int;
def part_window(
    base: HistoryBase, extra: list[QPred], order: list[QOrder], start: int, stop: int
) -> list[Task];
def field_order(field: str, desc: bool) -> list[QOrder];

def by_field(rows: list[Task], field: str, desc: bool);
def sorted_window(
    base: HistoryBase, parts: list[list[QPred]], field: str, desc: bool, start: int, end: int
) -> list[Task];
def board_columns(holder: Root) -> list[Column];
def column_window(
    base: HistoryBase, columns: list[Column], desc: bool, start: int, end: int
) -> list[Task];
