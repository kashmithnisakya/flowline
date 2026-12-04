impl line_counts(holder: Root, working: list[Task]) -> dict[str, int] {
    line_steps = steps_of(holder);
    line_steps.sort(key=lambda (s: WorkflowStep) { s.sort_order });
    counts: dict[str, int] = {};
    known: list[str] = [];
    first_of_kind: dict[str, str] = {};
    for st in line_steps {
        counts[jid(st)] = 0;
        known.append(jid(st));
        if st.kind not in first_of_kind {
            first_of_kind[st.kind] = jid(st);
        }
    }
    for t in working {
        key = landing_step(t, known, first_of_kind) if known else t.status;
        if key {
            counts[key] = counts.get(key, 0) + 1;
        }
    }
    return counts;
}

impl task_span(t: Task) -> list[str] {
    start = iso_day(t.start_date);
    due = iso_day(t.due_date);
    first = start or due;
    last = due or start;
    if first and last and first > last {
        return [last, first];
    }
    return [first, last];
}

impl RoadmapSnapshot.start with Root entry {
    ensure_tallies(here);
    p = resolve(self.project_id) if self.project_id else None;
    if isinstance(p, Project) and owned(here, p) {
        chosen: Project = p;
        visit [chosen];
    } else {
        report self.plan(here, [], "", {});
    }
}

impl RoadmapSnapshot.gather with Project entry {
    open_rows = project_open(here);
    recent = project_done_since(here, done_cutoff(WORKING_DONE_DAYS));
    report self.plan(root, open_rows, jid(here), line_counts(root, open_rows + recent));
    disengage;
}

impl RoadmapSnapshot.plan(
    holder: Root, open: list[Task], only: str, counts: dict[str, int]
) -> RoadmapData {
    lo = iso_day(self.from_date);
    hi = iso_day(self.to_date);
    if not lo or not hi or lo > hi {
        lo = shift_day(today_iso(), -14);
        hi = shift_day(today_iso(), 56);
    }
    pool = open;
    if only {
        for t in done_in_window(holder, lo, hi) {
            if t.project_id == only {
                pool.append(t);
            }
        }
    }
    placed: list[list[any]] = [];
    unscheduled = 0;
    for t in pool {
        span = task_span(t);
        if not span[0] {
            if t.status != "Done" {
                unscheduled = unscheduled + 1;
            }
            continue;
        }
        if span[0] <= hi and span[1] >= lo {
            placed.append([t, span[0], span[1]]);
        }
    }
    placed.sort(key=lambda (row: list[any]) { jid(row[0]); });
    placed.sort(key=lambda (row: list[any]) { row[1] });
    page = placed[:ROADMAP_MAX_ROWS];
    tasks: list[Task] = [row[0] for row in page];
    return RoadmapData(
        from_date=lo,
        to_date=hi,
        rows=hydrate_rows(holder, tasks),
        starts=[str(row[1]) for row in page],
        ends=[str(row[2]) for row in page],
        unscheduled=unscheduled,
        total=len(placed),
        truncated=len(placed) > ROADMAP_MAX_ROWS,
        counts=counts,
    );
}
