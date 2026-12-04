impl dayNumber(iso: str) -> int {
    return int(new(Date, iso + "T00:00:00Z").getTime() / DAY_MS + 0.5);
}

impl isoOfDay(n: int) -> str {
    return new(Date, n * DAY_MS).toISOString()[:10];
}

impl shiftIso(iso: str, days: int) -> str {
    return isoOfDay(dayNumber(iso) + days);
}

impl mondayOf(iso: str) -> str {
    return shiftIso(iso, -((dayNumber(iso) + 3) % 7));
}

impl pct(days: int, total: int) -> str {
    return str(days * 100.0 / total) + "%";
}

impl spanStyle(first: str, last: str, origin: int, total: int) -> dict[str, str] {
    a = dayNumber(first) - origin;
    b = dayNumber(last) - origin + 1;
    a = 0 if a < 0 else a;
    b = total if b > total else b;
    width = b - a if b > a else 1;
    return {"left": pct(a, total), "width": "max(24px, " + pct(width, total) + ")"};
}
