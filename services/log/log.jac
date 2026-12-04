glob IMPORT_PREFIX: str = "Imported from GitHub ",
     IMPORT_FOLD_MIN: int = 10;
def fill_day(day: LogDay) -> list[LogEntry];
def fold_imports(day: LogDay, rows: list[LogEntry]) -> list[LogEntry];
def days_newest_first(holder: Root, since: str, until: str) -> list[LogDay];
def range_rows(days: list[LogDay], start: int, size: int) -> list[LogEntry];
def range_total(days: list[LogDay]) -> int;
def day_slice(
    d: LogDay, offset: int, stop: int, loaded: dict[str, list[LogEntry]]
) -> list[LogEntry];

walker:prot ListLogEntries {
    has from_date: str,
        to_date: str,
        page: int = 1,
        page_size: int = 0,
        task_id: str = "",
        reports: list[LogPage] = [];
    can start with Root entry;

    can gather with Logs entry;
    def task_page(holder: Root, p: int, size: int, start: int, end: int) -> LogPage;
}

def log_totals(holder: Root, monday: str) -> LogTotals;
def log_day(holder: Root, date: str) -> LogDay;
def record_task_event(holder: Root, task: Task, activity: str, stamp: str);
def log_imports(holder: Root, fresh: list[Task], stamp: str);
def import_line(n: int, full_name: str, closed: bool) -> str;
def note_import_batch(holder: Root, batch: list[Task], stamp: str);
def sync_task_links(holder: Root, task: Task, note: str);
