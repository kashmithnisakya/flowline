impl inflight(key: str) -> any {
    return LOADS[key] if key in LOADS else None;
}

impl clampInt(v: any, low: int, high: int, fallback: int) -> int {
    n = int(v) if v else 0;
    if not n {
        return fallback;
    }
    return low if n < low else (high if n > high else n);
}

impl cachedShape -> dict[str, any] {
    fallback: dict[str, any] = {"chart": False, "groups": [4], "projects": 3, "people": 5};
    try {
        raw = localStorage.getItem(OVERVIEW_SHAPE_KEY) or "";
        if not raw {
            return fallback;
        }
        parsed: any = JSON.parse(raw);
        groups: list[int] = [];
        for n in (parsed["groups"] or []) {
            if len(groups) < 5 {
                groups.append(clampInt(n, 1, NEEDS_CAP, 1));
            }
        }
        return {
            "chart": bool(parsed["chart"]),
            "groups": groups if len(groups) > 0 else [4],
            "projects": clampInt(parsed["projects"], 1, 8, 3),
            "people": clampInt(parsed["people"], 1, 12, 5),
        };
    } except Exception as e {
        return fallback;
    }
}

impl localIso(d: any) -> str {
    shifted = new(Date, d.getTime() - d.getTimezoneOffset() * 60000);
    return shifted.toISOString()[:10];
}

impl shiftDay(iso: str, delta: int) -> str {
    d = new(Date, iso + "T00:00:00");
    d.setDate(d.getDate() + delta);
    return localIso(d);
}

impl mondayOf(iso: str) -> str {
    d = new(Date, iso + "T00:00:00");
    offset = int((d.getDay() + 6) % 7);
    return shiftDay(iso, -offset);
}

impl lastOf(xs: list[any], n: int) -> list[any] {
    start = len(xs) - n;
    return [x for (i, x) in enumerate(xs) if i >= start];
}

impl page -> JsxPage {
    has attention: list[TaskRow] = [],
        attentionTotal: int = 0,
        members: list[MemberView] = [],
        projects: list[Project] = [],
        counts: TaskTotals | None = None,
        logs: LogTotals | None = None,
        taskTotal: int = 0,
        reviewQueue: list[dict[str, any]] = [],
        quiet: list[dict[str, any]] = [],
        blockedInfo: dict[str, dict[str, any]] = {},
        blockedList: list[dict[str, any]] = [],
        loading: bool = True,
        failed: bool = False,
        dueRows: list[TaskRow] = [],
        dueLoaded: bool = False,
        dueHasMore: bool = False,
        dueFailed: bool = False,
        weekDone: list[int] = [0, 0, 0, 0, 0, 0, 0],
        weekAdded: int = -1,
        addedFailed: bool = False,
        orgName: str = cachedOrgName(),
        sharedLoaded: bool = False,
        steps: list[StepView] = [],
        templateName: str = "",
        ghConfigured: bool = False,
        ghConnected: bool = False,
        ghLogin: str = "",
        history: WeeklyHistory | None = None,
        historyProject: str = "all",
        historyWeeks: str = "12",
        historyLoading: bool = True,
        historyFailed: bool = False,
        doneWeeks: WeeklyHistory | None = None;

    async can with entry {
        await loadAll();
        await loadDue();
        await loadShared();
        orgName = await fetchOrgName();
    }

    async can with (historyProject, historyWeeks) entry {
        await loadHistory();
    }

    async def fetchSnapshot(monday: str) -> any {
        result = await (
            root spawn OverviewSnapshot(
                monday=monday, from_date=shiftDay(monday, -14), attention_size=24
            )
        );
        return result.reports[0] if result.reports else None;
    }
    async def fetchDue -> any {
        result = await (
            root spawn ListTasks(scope="working", sort="due", done_days=1, page_size=100)
        );
        got: TaskPage | None = result.reports[0] if result.reports else None;
        return got;
    }
    async def fetchHistory(projectId: str, weeks: int) -> any {
        result = await (
            root spawn TaskHistory(project_id=projectId, monday=mondayOf(todayIso()), weeks=weeks)
        );
        return result.reports[0] if result.reports else None;
    }
    async def loadAll {
        monday = mondayOf(todayIso());
        if not counts {
            loading = True;
        }
        failed = False;
        mine = False;
        if not inflight("snap") {
            LOADS["snap"] = shared(fetchSnapshot(monday));
            mine = True;
        }
        pending: any = LOADS["snap"];
        try {
            held: Kept = await pending;
            data: any = held.value;
            counts = data["counts"] if data else None;
            weekDone = data["counts"]["done_by_day"] if data else [0, 0, 0, 0, 0, 0, 0];
            logs = data["logs"] if data else None;
            attention = data["attention"] if data else [];
            attentionTotal = data["attention_total"] if data else 0;
            members = data["members"] if data else [];
            projects = data["projects"] if data else [];
            reviewQueue = data["review_queue"] if data else [];
            stale: list[dict[str, any]] = [];
            for r in (data["aging"] if data else []) {
                if r["status"] != "Blocked" and r["status"] != "Review" {
                    stale.append(r);
                }
            }
            quiet = stale;
            info: dict[str, dict[str, any]] = {};
            every: list[dict[str, any]] = [];
            for b in (data["blocked"] if data else []) {
                info[b["task_id"]] = b;
                every.append(b);
            }
            blockedInfo = info;
            blockedList = every;
            total = 0;
            for pt in (data["counts"]["projects"] if data else []) {
                total = total + pt["total"];
            }
            taskTotal = total;
        } except Exception as e {
            failed = True;
        }
        if mine {
            LOADS["snap"] = None;
        }
        loading = False;
    }
    async def loadDue {
        dueFailed = False;
        mine = False;
        if not inflight("due") {
            LOADS["due"] = shared(fetchDue());
            mine = True;
        }
        pending: any = LOADS["due"];
        try {
            held: Kept = await pending;
            got: any = held.value;
            dueRows = got.rows if got else [];
            dueHasMore = bool(got and got.has_more);
        } except Exception as e {
            dueFailed = True;
        }
        if mine {
            LOADS["due"] = None;
        }
        dueLoaded = True;
    }
    async def loadShared {
        ws = await loadWorkspace();
        named = "";
        for tpl in FLOW_LINE_TEMPLATES {
            if ws["template_key"] and tpl["key"] == ws["template_key"] {
                named = tpl["name"];
            }
        }
        gh: any = ws["github"];
        steps = ws["steps"];
        templateName = named;
        ghConfigured = bool(gh and gh.configured);
        ghConnected = bool(gh and gh.connected);
        ghLogin = gh.account_login if gh else "";
        sharedLoaded = True;
    }
    async def loadHistory {
        historyLoading = True;
        projectId = "" if historyProject == "all" else historyProject;
        weeks = int(historyWeeks);
        key = "hist:" + projectId + ":" + str(weeks);
        mine = False;
        if not inflight(key) {
            LOADS[key] = shared(fetchHistory(projectId, weeks));
            mine = True;
        }
        pending: any = LOADS[key];
        try {
            held: Kept = await pending;
            got: any = held.value;
            if historyProject == (projectId or "all") and historyWeeks == str(weeks) {
                history = got;
                historyFailed = False;
            }
            if got and projectId == "" and len(got.added) > 0 {
                weekAdded = got.added[len(got.added) - 1];
                addedFailed = False;
                doneWeeks = got;
            }
        } except Exception as e {
            historyFailed = True;
            if projectId == "" and weekAdded < 0 {
                addedFailed = True;
            }
        }
        if mine {
            LOADS[key] = None;
        }
        historyLoading = False;
    }

    today = todayIso();
    serverToday = new(Date).toISOString()[:10];
    monday = mondayOf(today);
    todayIdx = daysUntil(today, monday);
    sunday = shiftDay(monday, 6);
    activeMembers = [m for m in members if m.active];
    activeProjects = [p for p in projects if p.active];
    doneSpark = counts.done_by_week if counts and len(counts.done_by_week) == 4 else [0, 0, 0, 0];
    openCount = counts.open if counts else 0;
    doneEver = countAll(doneSpark);
    for pt in (counts.projects if counts else []) {
        doneEver = doneEver + pt.done;
    }
    early = (True if counts else False) and taskTotal == 0;
    shown: list[str] = [];
    flagged: list[str] = [];
    overdueRows: list[dict[str, any]] = [];
    blockedRows: list[dict[str, any]] = [];
    earlyDue: list[dict[str, any]] = [];
    byId: dict[str, TaskRow] = {};
    for t in attention {
        byId[t.id] = t;
    }
    for t in dueRows {
        byId[t.id] = t;
    }
    reviewOf: dict[str, dict[str, any]] = {};
    for r in reviewQueue {
        reviewOf[r["task_id"]] = r;
    }
    for t in attention {
        flagged.append(t.id);
        if t.status == "Blocked" {
            shown.append(t.id);
            info: dict[str, any] = blockedInfo[t.id] if t.id in blockedInfo else {};
            blockedRows.append(
                withBlocked(
                    workRow(t.id, t.title, t.project_name, t.assignee_names, "", False, t.status),
                    t.due_date,
                    today,
                    info,
                    info["since"] if "since" in info else t.updated_at[:10],
                ),
            );
        } elif t.due_date < today {
            shown.append(t.id);
            overdueRows.append(
                withReview(dueRow(t, today), reviewOf[t.id], t)
                    if t.id in reviewOf
                    else dueRow(t, today),
            );
        } elif t.id not in reviewOf {
            shown.append(t.id);
            earlyDue.append(dueRow(t, today));
        }
    }
    for b in blockedList {
        bid = b["task_id"];
        if bid not in flagged {
            flagged.append(bid);
        }
        if bid in shown {
            continue;
        }
        shown.append(bid);
        held = byId[bid] if bid in byId else None;
        blockedRows.append(
            withBlocked(
                workRow(
                    bid, b["title"], b["project"], splitNames(b["assignees"]), "", False, "Blocked"
                ),
                held.due_date if held else "",
                today,
                b,
                b["since"],
            ),
        );
    }
    overdueByProject: dict[str, int] = {};
    for t in dueRows {
        if t.status == "Done" or len(t.due_date) < 10 {
            continue;
        }
        if t.due_date < serverToday and t.id not in flagged {
            flagged.append(t.id);
        }
        if t.status == "Blocked" {
            continue;
        }
        if t.due_date < today and t.project_id {
            overdueByProject[t.project_id] = (
                overdueByProject[t.project_id] if t.project_id in overdueByProject else 0
            )
                + 1;
        }
        if t.id not in shown and t.due_date < today {
            shown.append(t.id);
            overdueRows.append(
                withReview(dueRow(t, today), reviewOf[t.id], t)
                    if t.id in reviewOf
                    else dueRow(t, today),
            );
        }
    }
    reviewRows: list[dict[str, any]] = [];
    for r in reviewQueue {
        if r["task_id"] in shown {
            continue;
        }
        shown.append(r["task_id"]);
        waited = r["waiting_days"];
        held = byId[r["task_id"]] if r["task_id"] in byId else None;
        due = r["review_due"];
        if len(due) < 10 and held {
            due = held.due_date;
        }
        dated = len(due) >= 10;
        reviewRow = withReview(
            workRow(
                r["task_id"],
                r["title"],
                r["project"],
                held.assignee_names if held else [],
                relDay(due, today)
                    if dated
                    else ("waiting " + plural(waited, "day", "days") if waited > 0 else ""),
                dated and due < today,
                "Review",
            ),
            r,
            held,
        );
        reviewRow["sortDue"] = due[:10] if dated else "9999-12-31";
        reviewRows.append(reviewRow);
    }
    reviewRows = sorted(reviewRows, key=lambda (x: dict[str, any]) { x["sortDue"] });
    weekDueRows: list[dict[str, any]] = earlyDue;
    for t in dueRows {
        if t.status == "Done"
            or t.status == "Blocked"
            or len(t.due_date) < 10
            or t.id in shown
            or t.due_date > sunday
        {
            continue;
        }
        shown.append(t.id);
        weekDueRows.append(dueRow(t, today));
    }
    lastDue = dueRows[len(dueRows) - 1].due_date if len(dueRows) > 0 else "";
    dueCut = dueHasMore and len(lastDue) >= 10 and lastDue <= sunday;
    quietRows: list[dict[str, any]] = [];
    for q in quiet {
        if q["task_id"] in shown {
            continue;
        }
        shown.append(q["task_id"]);
        quietRows.append(
            workRow(
                q["task_id"],
                q["title"],
                q["project"],
                splitNames(q["assignees"]),
                plural(q["idle_days"], "day", "days") + " idle",
                False,
                q["status"],
            ),
        );
    }
    hiddenAttention = attentionTotal - len(flagged);
    if hiddenAttention < 0 {
        hiddenAttention = 0;
    }
    groups: list[dict[str, any]] = [];
    if len(overdueRows) > 0 or hiddenAttention > 0 {
        groups.append(
            group("overdue", "Overdue", "alarm", overdueRows, hiddenAttention, "overdue")
        );
    }
    if len(blockedRows) > 0 {
        groups.append(group("blocked", "Blocked", "alarm", blockedRows, 0, "blocked"));
    }
    if len(reviewRows) > 0 {
        groups.append(
            group("review", "Waiting on review", "amber", reviewRows, 0, "waiting on review")
        );
    }
    if len(weekDueRows) > 0 {
        groups.append(
            group("due", "Due this week", "sky", weekDueRows, -1 if dueCut else 0, "due this week")
        );
    }
    if len(quietRows) > 0 {
        groups.append(group("quiet", "Gone quiet", "muted", quietRows, 0, "gone quiet"));
    }
    for g in groups {
        for row in g["rows"] {
            known = byId[row["id"]] if row["id"] in byId else None;
            row["step"] = stepChip(steps, known.step_id, known.status)
                if known
                else stepChip(steps, "", row["status"]);
        }
    }
    overdueCount = counts.overdue if counts else 0;
    figures = [
        {"label": "Done this week", "value": str(doneSpark[3]), "alarm": False},
        {
            "label": "Added this week",
            "value": str(weekAdded) if weekAdded >= 0 else ("-" if addedFailed else "…"),
            "alarm": False,
        },
        {"label": "Open", "value": str(openCount), "alarm": False},
        {"label": "Overdue", "value": str(overdueCount), "alarm": overdueCount > 0},
    ];
    doneLabels: list[str] = [prettyDay(w) for w in lastOf(doneWeeks.weeks if doneWeeks else [], 8)];
    doneCounts: list[int] = lastOf(doneWeeks.finished if doneWeeks else [], 8);
    addedCounts: list[int] = lastOf(doneWeeks.added if doneWeeks else [], 8);
    anyDone = countAll(weekDone) + countAll(doneSpark) > 0;
    dayRows: list[dict[str, any]] = [];
    for i in range(7) {
        if i < 5 or weekDone[i] > 0 or todayIdx >= 5 {
            dayRows.append({
                "name": DAY_NAMES[i],
                "label": DAY_LABELS[i],
                "value": weekDone[i],
                "future": i > todayIdx,
                "today": i == todayIdx,
            });
        }
    }
    chartState = "loading" if loading else ("chart" if anyDone else "none");
    chartNote = "Tasks moved to Done per day. Days still ahead are outlined."
        if chartState != "none"
        else "Nothing has moved to Done in four weeks, so there is no day chart yet.";
    projRows: list[dict[str, any]] = [];
    for p in activeProjects {
        pid = jid(p);
        tally: dict[str, int] = {"total": 0, "done": 0, "blocked": 0};
        for pt in (counts.projects if counts else []) {
            if pt.project_id == pid {
                tally = {"total": pt.total, "done": pt.done, "blocked": pt.blocked};
            }
        }
        openN = tally["total"] - tally["done"];
        alarm = tally["blocked"] + (overdueByProject[pid] if pid in overdueByProject else 0);
        if alarm > openN {
            alarm = openN;
        }
        projRows.append({
            "id": pid,
            "name": p.name,
            "done": tally["done"],
            "open": openN - alarm,
            "alarm": alarm,
            "total": tally["total"],
        });
    }
    personOpen: dict[str, int] = {};
    personDone: dict[str, int] = {};
    for mt in (counts.members if counts else []) {
        personOpen[mt.member_id] = mt.open;
        personDone[mt.member_id] = mt.done_in_week;
    }
    personDays: dict[str, list[int]] = {};
    for md in (logs.members if logs else []) {
        personDays[md.name] = md.by_day;
    }
    personLate: dict[str, int] = {};
    for t in dueRows {
        if t.status != "Done" and len(t.due_date) >= 10 and t.due_date < today {
            for aid in t.assignee_ids {
                personLate[aid] = (personLate[aid] if aid in personLate else 0) + 1;
            }
        }
    }
    lateCut = dueHasMore and len(lastDue) >= 10 and lastDue < today;
    peopleRows = [
        {
            "id": m.id,
            "name": m.name,
            "color": m.color,
            "open": personOpen[m.id] if m.id in personOpen else 0,
            "done": personDone[m.id] if m.id in personDone else 0,
            "late": (
                "-"
                    if dueFailed
                    else (
                        str(personLate[m.id] if m.id in personLate else 0)
                        + ("+" if lateCut else "")
                    )
            )
                if dueLoaded
                else "",
            "lateAlarm": m.id in personLate,
            "byDay": personDays[m.name]
                if m.name in personDays and len(personDays[m.name]) == 7
                else [0, 0, 0, 0, 0, 0, 0],
        }
        for m in activeMembers
    ];
    shapeReady = not loading and not failed and dueLoaded;
    groupRows: list[int] = [];
    for g in groups {
        groupRows.append(len(g["rows"]) if len(g["rows"]) < NEEDS_CAP else NEEDS_CAP);
    }
    shapeStamp = str(chartState == "chart")
        + "|"
        + ",".join([str(n) for n in groupRows])
        + "|"
        + str(len(activeProjects))
        + "|"
        + str(len(activeMembers));
    useEffect(
        lambda -> any {
            if shapeReady {
                try {
                    localStorage.setItem(
                        OVERVIEW_SHAPE_KEY,
                        JSON.stringify({
                            "chart": chartState == "chart",
                            "groups": groupRows,
                            "projects": len(activeProjects),
                            "people": len(activeMembers),
                        }),
                    );
                } except Exception as e {
                    groupRows = groupRows;
                }
            }
            return lambda { groupRows = groupRows; };
        },
        [shapeReady, shapeStamp],
    );
    noPeople = len(activeMembers) == 0;
    noProject = len(activeProjects) == 0;
    firstStepName = steps[0].name if len(steps) > 0 else "";
    checklist: list[dict[str, any]] = [];
    checklist = checklist + [
        {
            "key": "flow",
            "title": "Pick how work moves",
            "detail": (
                (templateName + " template, " if templateName else "")
                + plural(len(steps), "step", "steps")
                + ("." if templateName else " on your flow line.")
            )
                if len(steps) > 0
                else "Start from a template or draw your own steps.",
            "done": len(steps) > 0,
            "action": "Redraw" if len(steps) > 0 else "Pick a flow line",
            "to": "/flowlines",
            "primary": False,
        },
    ];
    checklist = checklist + [
        {
            "key": "people",
            "title": "Add the people you track",
            "detail": "Add teammates so work can be assigned."
                if noPeople
                else plural(len(activeMembers), "person", "people") + " on the roster.",
            "done": not noPeople,
            "action": "Add a person" if noPeople else "People",
            "to": "/workspace?tab=people",
            "primary": False,
        },
    ];
    checklist = checklist + [
        {
            "key": "task",
            "title": "Add your first task",
            "detail": "Tasks live in a project, so add one first."
                if noProject and taskTotal == 0
                else (
                    ("It lands in " + firstStepName + ".")
                        if firstStepName
                        else "It lands in the first column of the board."
                ),
            "done": taskTotal > 0,
            "action": "Add a project" if noProject else "New task",
            "to": "/workspace?tab=projects" if noProject else "/board?new=1",
            "primary": False,
        },
    ];
    if ghConfigured {
        checklist.append({
            "key": "github",
            "title": "Connect GitHub",
            "detail": ("Connected as @" + ghLogin + ".")
                if ghConnected and ghLogin
                else "Optional. Import issues and let a merged pull request move its card.",
            "done": ghConnected,
            "action": "" if ghConnected else "Connect",
            "to": "/workspace?tab=github",
            "primary": False,
        });
    }
    requiredOpen = 0;
    for s in checklist {
        if not s["done"] and s["key"] != "github" {
            if requiredOpen == 0 {
                s["primary"] = True;
            }
            requiredOpen = requiredOpen + 1;
        }
    }
    sideChecklist = not early and doneEver == 0 and sharedLoaded and requiredOpen > 0;
    checklistTitle = "Get " + (orgName or "your workspace") + " moving";
    earlyNote = "Figures and charts appear once there is a task. Until then there is nothing to "
        "count, so nothing is shown.";

    historyProjects = [[jid(p), p.name] for p in activeProjects];
    shape = cachedShape();
    zones = "grid gap-4 @min-[60rem]:grid-cols-[minmax(0,3fr)_minmax(0,2fr)] "
        "@min-[60rem]:items-start";
    side = "flex min-w-0 flex-col gap-4";
    def overTime(pending: bool) -> JsxElement {
        return <OverTime
            history={history}
            filters={<HistoryFilters projects={historyProjects} project={historyProject} weeks={historyWeeks} onProject={lambda (v: str) { historyProject = v; }} onWeeks={lambda (v: str) { historyWeeks = v; }} />}
            loading={historyLoading}
            failed={historyFailed}
            onRetry={loadHistory}
        >
            <ProjectBars
                rows={[] if pending else projRows}
                placeholder={pending}
                placeholderRows={shape["projects"]}
            />
            <ThisWeek
                days={[] if pending else dayRows}
                chartState={("loading" if shape["chart"] else "none") if pending else chartState}
                chartNote={"" if pending else chartNote}
                placeholder={pending}
            />
            <PeopleUpdates
                rows={[] if pending else peopleRows}
                dayNames={DAY_LABELS}
                todayIndex={todayIdx}
                placeholder={pending}
                placeholderRows={shape["people"]}
            />
        </OverTime>;
    }

    def loadFrame -> JsxElement {
        return <div key="sk" className="flex flex-col gap-4" aria-busy="true">
            <OverviewFigures figures={[]} placeholder={True} />
            <div className={zones}>
                <NeedsYou groups={[]} placeholder={True} placeholderRows={shape["groups"]} />
                <div className={side}>
                    <ThroughputChart labels={[]} finished={[]} added={[]} pending={True} />
                    <PeopleTable rows={[]} placeholder={True} placeholderRows={shape["people"]} />
                </div>
            </div>
            {overTime(True)}
        </div>;
    }

    return <div className="@container flex flex-col gap-4">
        <header className="flex flex-wrap items-center gap-x-4 gap-y-2">
            <h1 className="page-title">Overview</h1>
            <span className="meta">{"Every project, week of " + prettyDay(monday)}</span>
            {
                if not early {
                    <StandupButton key="standup" className="ml-auto" />
                }
            }
        </header>
        <Reveal ready={not loading} frame={loadFrame()}>
            {
                if failed {
                    <LoadFailed
                        key="failed"
                        title="Could not load the overview"
                        onRetry={lambda {
                            launch(loadAll());
                            if dueFailed {
                                launch(loadDue());
                            }
                            if historyFailed {
                                launch(loadHistory());
                            }
                        }}
                    />
                } elif early {
                    <div key="first" className={zones}>
                        {
                            if sharedLoaded {
                                <FirstRun key="list" title={checklistTitle} items={checklist} />
                            } else {
                                <div key="listsk" className="space-y-3">
                                    {
                                        for i in range(4) {
                                            <Skeleton
                                                key={str(i)}
                                                className="h-12 w-full rounded-xl"
                                            />
                                        }
                                    }
                                </div>
                            }
                        }
                        <ThisWeek key="note" days={[]} note={earlyNote} />
                    </div>
                } else {
                    <div key="body" className="flex flex-col gap-4">
                        <OverviewFigures figures={figures} />
                        <div className={zones}>
                            <NeedsYou
                                groups={groups}
                                pending={not dueLoaded}
                                failNote={"Could not check what is due this week." if dueFailed else ""}
                                onRetry={loadDue}
                            />
                            <div className={side}>
                                {
                                    if sideChecklist {
                                        <FirstRun
                                            key="list"
                                            title={checklistTitle}
                                            items={checklist}
                                        />
                                    }
                                }
                                <ThroughputChart
                                    labels={doneLabels}
                                    finished={doneCounts}
                                    added={addedCounts}
                                    pending={not doneWeeks and historyLoading}
                                    failed={not doneWeeks and historyFailed}
                                    onRetry={loadHistory}
                                />
                                <PeopleTable rows={peopleRows} />
                            </div>
                        </div>
                        {overTime(False)}
                    </div>
                }
            }
        </Reveal>
    </div>;
}
