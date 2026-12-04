impl text_of(t: Task, field: str) -> str {
    match field {
        case "status":
            return t.status;
        case "step_id":
            return t.step_id;
        case "done_at":
            return t.done_at;
        case "category":
            return t.category;
        case "priority":
            return t.priority;
        case "project_id":
            return t.project_id;
        case "title_key":
            return t.title_key;
        case "category_key":
            return t.category_key;
        case "due_key":
            return t.due_key;
        case "created_at":
            return t.created_at;
        case "updated_at":
            return t.updated_at;
        case _:
            return t.row_key;
    }
}

impl number_of(t: Task, field: str) -> float {
    match field {
        case "estimate":
            return t.estimate;
        case "priority_rank":
            return float(t.priority_rank);
        case _:
            return t.sort_order;
    }
}

impl meets(t: Task, preds: list[QPred]) -> bool {
    for p in preds {
        if p.field in NUMBER_FIELDS {
            have = number_of(t, p.field);
            if p.op == "==" and not (have == p.number) {
                return False;
            }
            if p.op == "!=" and not (have != p.number) {
                return False;
            }
            if p.op == "<" and not (have < p.number) {
                return False;
            }
            if p.op == "<=" and not (have <= p.number) {
                return False;
            }
            if p.op == ">" and not (have > p.number) {
                return False;
            }
            if p.op == ">=" and not (have >= p.number) {
                return False;
            }
        } else {
            said = text_of(t, p.field);
            if p.op == "==" and not (said == p.value) {
                return False;
            }
            if p.op == "!=" and not (said != p.value) {
                return False;
            }
            if p.op == "<" and not (said < p.value) {
                return False;
            }
            if p.op == "<=" and not (said <= p.value) {
                return False;
            }
            if p.op == ">" and not (said > p.value) {
                return False;
            }
            if p.op == ">=" and not (said >= p.value) {
                return False;
            }
        }
    }
    return True;
}

impl base_tasks(base: HistoryBase) -> list[Task] {
    m = base.member;
    p = base.project;
    b = base.box;
    if base.via == "member" and m is not None {
        return [m <-:AssignedTo:<-];
    }
    if base.via == "project" and p is not None {
        return [p --> [?:Task]];
    }
    rows: list[Task] = [];
    if b is not None {
        for each in [b --> [?:Project]] {
            rows.extend([each --> [?:Task]]);
        }
    }
    return rows;
}

impl part_rows(base: HistoryBase, extra: list[QPred]) -> list[Task] {
    preds = base.preds + extra;
    return [t for t in base_tasks(base) if meets(t, preds)];
}

impl part_count(base: HistoryBase, extra: list[QPred]) -> int {
    return len(part_rows(base, extra));
}

impl parts_count(base: HistoryBase, parts: list[list[QPred]]) -> int {
    n = 0;
    for extra in parts {
        n = n + part_count(base, extra);
    }
    return n;
}

impl by_field(rows: list[Task], field: str, desc: bool) {
    rows.sort(key=lambda (t: Task) -> str { t.row_key });
    if field in NUMBER_FIELDS {
        rows.sort(key=lambda (t: Task) -> float { number_of(t, field) }, reverse=desc);
    } else {
        rows.sort(key=lambda (t: Task) -> str { text_of(t, field) }, reverse=desc);
    }
}

impl sorted_window(
    base: HistoryBase, parts: list[list[QPred]], field: str, desc: bool, start: int, end: int
) -> list[Task] {
    pool: list[Task] = [];
    for extra in parts {
        pool.extend(part_rows(base, extra));
    }
    by_field(pool, field, desc);
    return pool[start:end];
}

impl board_columns(holder: Root) -> list[Column] {
    steps = steps_of(holder);
    steps.sort(key=lambda (s: WorkflowStep) -> float { s.sort_order });
    steps.sort(key=lambda (s: WorkflowStep) -> float { s.x });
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
            pool.extend(part_rows(base, extra));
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
