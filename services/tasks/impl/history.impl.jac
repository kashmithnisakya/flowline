impl task_query(base: HistoryBase, extra: list[QPred], order: list[QOrder]) -> GraphQuery {
    preds = base.preds + extra;
    hops: list[QHop] = [];
    if base.via == "member" {
        hops.append(QHop(dir=EdgeDir.IN.value, edge=AssignedTo, nd=Task, preds=preds));
    } elif base.via == "project" {
        hops.append(QHop(dir=EdgeDir.OUT.value, nd=Task, preds=preds));
    } else {
        hops.append(QHop(dir=EdgeDir.OUT.value, nd=Project));
        hops.append(QHop(dir=EdgeDir.OUT.value, nd=Task, preds=preds));
    }
    return GraphQuery(base.origin, hops=hops, order=order);
}

impl part_count(base: HistoryBase, extra: list[QPred]) -> int {
    return len(refs(task_query(base, extra, []), lazy=True));
}

impl parts_count(base: HistoryBase, parts: list[list[QPred]]) -> int {
    n = 0;
    for extra in parts {
        n = n + part_count(base, extra);
    }
    return n;
}

impl part_window(
    base: HistoryBase, extra: list[QPred], order: list[QOrder], start: int, stop: int
) -> list[Task] {
    rows: list[Task] = [];
    for t in refs(task_query(base, extra, order), slc=slice(start, stop)) {
        if isinstance(t, Task) {
            rows.append(t);
        }
    }
    return rows;
}

impl field_order(field: str, desc: bool) -> list[QOrder] {
    return [QOrder(field=field, desc=desc), QOrder(field="row_key")];
}

impl by_field(rows: list[Task], field: str, desc: bool) {
    rows.sort(key=lambda (t: Task) { t.row_key });
    rows.sort(key=lambda (t: Task) { getattr(t, field); }, reverse=desc);
}

impl sorted_window(
    base: HistoryBase, parts: list[list[QPred]], field: str, desc: bool, start: int, end: int
) -> list[Task] {
    order = field_order(field, desc);
    if len(parts) == 1 {
        return part_window(base, parts[0], order, start, end);
    }
    pool: list[Task] = [];
    for extra in parts {
        pool.extend(part_window(base, extra, order, 0, end));
    }
    by_field(pool, field, desc);
    return pool[start:end];
}

impl board_columns(holder: Root) -> list[Column] {
    steps = steps_of(holder);
    steps.sort(key=lambda (s: WorkflowStep) { s.sort_order });
    steps.sort(key=lambda (s: WorkflowStep) { s.x });
    columns: list[Column] = [];
    if len(steps) == 0 {
        for st in STATUSES {
            columns.append(Column(key=st, parts=[[QPred(field="status", op="==", value=st)]]));
        }
        return columns;
    }
    first_of_kind: dict[str, int] = {};
    stepless: list[QPred] = [];
    for (i, s) in enumerate(steps) {
        sid = jid(s);
        columns.append(Column(key=sid, parts=[[QPred(field="step_id", op="==", value=sid)]]));
        stepless.append(QPred(field="step_id", op="!=", value=sid));
        if s.kind not in first_of_kind {
            first_of_kind[s.kind] = i;
        }
    }
    for st in STATUSES {
        kind = STATUS_KIND[st] if st in STATUS_KIND else "active";
        at = first_of_kind[kind] if kind in first_of_kind else 0;
        columns[at].parts.append(stepless + [QPred(field="status", op="==", value=st)]);
    }
    return columns;
}

impl column_window(
    base: HistoryBase, columns: list[Column], desc: bool, start: int, end: int
) -> list[Task] {
    walk = [c for c in columns];
    if desc {
        walk.reverse();
    }
    order = field_order("sort_order", False);
    rows: list[Task] = [];
    offset = start;
    size = end - start;
    for c in walk {
        if len(rows) >= size {
            break;
        }
        need = offset + size - len(rows);
        pool: list[Task] = [];
        for extra in c.parts {
            pool.extend(part_window(base, extra, order, 0, need));
        }
        if len(pool) <= offset {
            offset = offset - len(pool);
            continue;
        }
        by_field(pool, "sort_order", False);
        rows.extend(pool[offset:need]);
        offset = 0;
    }
    return rows;
}
