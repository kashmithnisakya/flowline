glob WEEKDAY: list[str] = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
def:pub dueWords(iso: str, status: str, today: str) -> str;
def leadNote(notes: str, anyLine: bool) -> str;

def:pub isLate(t: TaskRow, today: str) -> bool;
def:pub alertLine(t: TaskRow, today: str) -> str;
