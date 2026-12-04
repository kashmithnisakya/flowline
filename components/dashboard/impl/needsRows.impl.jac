impl relDay(iso: str, today: str) -> str {
    diff = daysUntil(iso, today);
    if diff < 0 {
        late = 0 - diff;
        return str(late) + (" day" if late == 1 else " days");
    }
    if diff == 0 {
        return "today";
    }
    if diff == 1 {
        return "tomorrow";
    }
    d = new(Date, iso[:10] + "T00:00:00");
    t = new(Date, today[:10] + "T00:00:00");
    dayIdx = int((d.getDay() + 6) % 7);
    if diff < 7 and dayIdx > int((t.getDay() + 6) % 7) {
        return DAY_LABELS[dayIdx];
    }
    return prettyDay(iso);
}

impl sinceDay(iso: str, today: str) -> str {
    if len(iso) < 10 {
        return "";
    }
    ago = daysUntil(today, iso);
    if ago <= 0 {
        return "since today";
    }
    return "since yesterday" if ago == 1 else "since " + prettyDay(iso);
}

impl plainLine(text: str) -> str {
    line = text.strip().split("\n")[0].replace("**", "").strip();
    if len(line) > 11 and line[4] == "-" and line[7] == "-" and line[10] == ":" {
        line = line[11:].strip();
    }
    return line;
}

impl plural(n: int, one: str, many: str) -> str {
    return str(n) + " " + (one if n == 1 else many);
}

impl countAll(xs: list[int]) -> int {
    n = 0;
    for x in xs {
        n = n + x;
    }
    return n;
}

impl splitNames(joined: str) -> list[str] {
    return [n.strip() for n in joined.split(",") if n.strip()];
}

impl stepChip(steps: list[StepView], stepId: str, status: str) -> dict[str, str] {
    for s in steps {
        if stepId and s.id == stepId {
            return {"name": s.name, "color": s.color, "kind": s.kind};
        }
    }
    kind = STATUS_KIND[status] if status in STATUS_KIND else "active";
    return {"name": status or "Open", "color": KIND_COLORS[kind], "kind": kind};
}

impl workRow(
    id: str, title: str, meta: str, names: list[str], time: str, late: bool, status: str
) -> dict[str, any] {
    return {
        "id": id,
        "title": title,
        "meta": meta,
        "note": "",
        "noteWarn": False,
        "names": names,
        "time": time,
        "late": late,
        "status": status,
        "step": {},
    };
}

impl dueRow(t: TaskRow, today: str) -> dict[str, any] {
    return workRow(
        t.id,
        t.title,
        t.project_name,
        t.assignee_names,
        relDay(t.due_date, today),
        t.due_date < today,
        t.status,
    );
}

impl withBlocked(
    row: dict[str, any], due: str, today: str, info: dict[str, any], since: str
) -> dict[str, any] {
    late = len(due) >= 10 and due < today;
    row["late"] = late;
    row["time"] = relDay(due, today) if late else sinceDay(since, today);
    row["note"] = plainLine(info["reason"]) if "reason" in info else "";
    return row;
}

impl withReview(row: dict[str, any], r: dict[str, any], held: any) -> dict[str, any] {
    reviewer = r["reviewer"];
    pr = "PR linked" if r["pr_link"] else "";
    if held and held.pr_number > 0 {
        pr = "PR #" + str(held.pr_number);
    }
    if reviewer {
        row["names"] = [reviewer];
    }
    row["meta"] = " · ".join([part for part in [row["meta"], pr] if part]);
    row["note"] = (reviewer.split(" ")[0] + " reviewing") if reviewer else "no reviewer";
    row["noteWarn"] = not reviewer;
    return row;
}

impl group(
    key: str, label: str, tone: str, rows: list[dict[str, any]], more: int, what: str
) -> dict[str, any] {
    return {
        "key": key,
        "label": label,
        "tone": tone,
        "rows": rows,
        "more": more,
        "moreLabel": what,
    };
}
