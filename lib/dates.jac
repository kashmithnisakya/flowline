glob MONTH_SHORT: list[str] = [
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec",
];
def:pub todayIso -> str;
def:pub prettyDay(iso: str) -> str;
def:pub daysUntil(iso: str, fromIso: str) -> int;
def:pub dueTone(iso: str, status: str, today: str) -> str;

def:pub dueLabel(iso: str, status: str, today: str) -> str;
