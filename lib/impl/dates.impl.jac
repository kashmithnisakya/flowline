impl todayIso -> str {
    d = new(Date);
    shifted = new(Date, d.getTime() - d.getTimezoneOffset() * 60000);
    return shifted.toISOString()[:10];
}

impl prettyDay(iso: str) -> str {
    if len(iso) < 10 {
        return iso;
    }
    return MONTH_SHORT[int(iso[5:7]) - 1] + " " + str(int(iso[8:10]));
}

impl daysUntil(iso: str, fromIso: str) -> int {
    a = new(Date, iso[:10] + "T00:00:00");
    b = new(Date, fromIso[:10] + "T00:00:00");
    return int(Math.round((a.getTime() - b.getTime()) / 86400000));
}

impl dueTone(iso: str, status: str, today: str) -> str {
    if len(iso) < 10 or status == "Done" {
        return "";
    }
    diff = daysUntil(iso, today);
    if diff < 0 {
        return "overdue";
    }
    if diff <= 2 {
        return "soon";
    }
    return "";
}

impl dueLabel(iso: str, status: str, today: str) -> str {
    if len(iso) < 10 {
        return iso;
    }
    tone = dueTone(iso, status, today);
    if tone == "" {
        return prettyDay(iso);
    }
    diff = daysUntil(iso, today);
    if diff < 0 {
        return str(-diff) + "d overdue";
    }
    if diff == 0 {
        return "Today";
    }
    if diff == 1 {
        return "Tomorrow";
    }
    return "In " + str(diff) + " days";
}
