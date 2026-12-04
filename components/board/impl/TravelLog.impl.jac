impl pad2(n: int) -> str {
    return ("0" + str(n))[-2:];
}

impl stampOf(row: LogEntry, today: str) -> str {
    if not row.at {
        return prettyDay(row.date);
    }
    d = new(Date, row.at);
    if isNaN(d.getTime()) {
        return prettyDay(row.date);
    }
    local = new(Date, d.getTime() - d.getTimezoneOffset() * 60000);
    day = local.toISOString()[:10];
    clock = pad2(int(d.getHours())) + ":" + pad2(int(d.getMinutes()));
    if daysUntil(day, today) > -7 {
        return DAY_SHORT[int(d.getDay())] + " " + str(int(d.getDate())) + " " + clock;
    }
    return prettyDay(day) + " " + clock;
}

impl byStamp(row: LogEntry) -> str {
    return row.at or row.date;
}

impl TravelLog(taskId: str, since: str = "", refreshKey: str = "") -> JsxElement {
    has rows: list[LogEntry] = [];

    async can with (taskId, refreshKey) entry {
        today = todayIso();
        now = new(Date, today + "T00:00:00").getTime();
        base = now - FALLBACK_DAYS * 86400000;
        if len(since) >= 10 {
            base = new(Date, since[:10] + "T00:00:00").getTime();
        }
        start = new(Date, base - 86400000).toISOString()[:10];
        until = new(Date, now + 2 * 86400000).toISOString()[:10];
        try {
            result = await (
                root spawn ListLogEntries(
                    from_date=start, to_date=until, task_id=taskId, page_size=200
                )
            );
            page: LogPage | None = result.reports[0] if result.reports else None;
            got: list[LogEntry] = page.rows if page else [];
            ordered = sorted(got, key=byStamp, reverse=True);
            rows = ordered;
        } except Exception as e {
            rows = [];
        }
    }

    today = todayIso();
    return <section className="grid gap-2" hidden={len(rows) == 0} aria-label="Travel so far">
        <h3 className="text-[13px] font-semibold">Travel so far</h3>
        <ol className="border-t">
            {
                for row in rows {
                    <li
                        key={jid(row)}
                        className="grid grid-cols-[6.25rem_minmax(0,1fr)] gap-2.5 border-b py-2 text-[13px] leading-snug"
                    >
                        <time
                            className="num pt-px text-xs text-subtle"
                            dateTime={row.at or row.date}
                        >{stampOf(row, today)}</time>
                        <span className="min-w-0 break-words">
                            {row.activity}
                            {
                                if row.notes {
                                    <span key="note" className="text-muted-foreground">
                                        {" · " + row.notes}
                                    </span>
                                }
                            }
                        </span>
                    </li>
                }
            }
        </ol>
    </section>;
}
