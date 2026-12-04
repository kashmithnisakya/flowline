glob DAY_MS: int = 86400000;

def:pub dayNumber(iso: str) -> int;

def:pub isoOfDay(n: int) -> str;

def:pub shiftIso(iso: str, days: int) -> str;
def:pub mondayOf(iso: str) -> str;

def:pub pct(days: int, total: int) -> str;
def:pub spanStyle(first: str, last: str, origin: int, total: int) -> dict[str, str];
