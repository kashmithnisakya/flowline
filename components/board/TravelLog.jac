glob DAY_SHORT: list[str] = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"],
     FALLBACK_DAYS: int = 180;

def pad2(n: int) -> str;
def stampOf(row: LogEntry, today: str) -> str;

def byStamp(row: LogEntry) -> str;

def:pub TravelLog(taskId: str, since: str = "", refreshKey: str = "") -> JsxElement;
