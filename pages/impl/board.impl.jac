impl page -> JsxPage {
    has showAllDone: bool = False,
        tasks: list[TaskRow] = [],
        olderDone: list[TaskRow] = [],
        olderTotal: int = 0,
        olderPage: int = 0,
        olderMore: bool = False,
        loadingOlder: bool = False,
        olderRef: Ref[any] = Ref(),
        rowsRef: Ref[any] = Ref(),
        filterRef: Ref[any] = Ref(),
        workingTruncated: bool = False,
        knownCategories: list[str] = [],
        members: list[MemberView] = [],
        roleRows: list[RoleView] = [],
        projects: list[Project] = cachedProjects(),
        steps: list[StepView] = [],
        flowName: str = "Flow line",
        repos: list[RepoView] = [],
        ghConnected: bool = False,
        webhookLive: bool = False,
        drainTick: int = 0,
        snapshotRef: Ref[any] = Ref(),
        syncing: bool = False,
        syncNote: str = "",
        loading: bool = True,
        movesRef: Ref[any] = Ref(),
        loadReqRef: Ref[any] = Ref(),
        pickedRef: Ref[str] = Ref(currentProject()),
        fProject: str = currentProject(),
        loadedProject: str = "",
        fAssignee: str = "All",
        fCategory: str = "All",
        fTag: str = "All",
        fEstimate: str = "All",
        fPriority: str = "All",
        filterSets: list[FilterSetView] = [],
        activeSet: str = "",
        lastSetName: str = "",
        filtersReady: bool = False,
        savedRef: Ref[any] = Ref(),
        boardQuery: str = "",
        hideEmpty: bool = False,
        hideDone: bool = False,
        dialogOpen: bool = False,
        editingId: str = "",
        form: dict[str, str] = BLANK_TASK,
        fAssignees: list[str] = [],
        baseForm: dict[str, str] = BLANK_TASK,
        baseAssignees: list[str] = [],
        switchTo: dict[str, str] = NO_SWITCH,
        switchRow: Ref[any] = Ref(),
        moveTaskId: str = "",
        moveTaskTitle: str = "",
        moveStatus: str = "",
        moveKind: str = "handoff",
        mForm: dict[str, str] = BLANK_MOVE,
        saving: bool = False,
        loadFailed: bool = False,
        retrying: bool = False,
        loadedAt: str = "",
        pendingTaskId: str = "",
        closed: list[str] = [],
        doneOpen: bool = False,
        proposal: any = currentProposal();

    async can with entry {
        movesRef.current = 0;
        kept = readBoardFilters();
        if kept["ok"] {
            await adoptFilters(kept["filters"], kept["set"], pickedRef.current or "");
            lastSetName = kept["name"];
        }
        w: any = window;
        params: any = new(w.URLSearchParams, w.location.search);
        wanted = params.get("task") or "";
        if wanted {
            pendingTaskId = str(wanted);
        }
        if params.get("new") {
            pendingTaskId = "new";
        }
        await boot();
    }
    useEffect(
        lambda {
            if pendingTaskId and not loading {
                if pendingTaskId == "new" {
                    openCreate("");
                } else {
                    launch(openById(pendingTaskId));
                }
                pendingTaskId = "";
                w: any = window;
                if w.location.search {
                    w.history.replaceState(None, "", w.location.pathname);
                }
            }
        },
        [pendingTaskId, loading, len(tasks)],
    );
    useEffect(
        lambda -> any {
            onFocus = lambda {
                d = new(Date);
                age: float = (d.getTime() as float) - (snapshotRef.current or 0.0);
                if age >= POLL_MS {
                    launch(refreshTasks());
                }
            };
            onRefresh = lambda { refreshTasks() };
            window.addEventListener("focus", onFocus);
            window.addEventListener("flowline:refresh", onRefresh);
            onOpenTask = lambda (e: any) { pendingTaskId = str(e.detail or ""); };
            onNewTask = lambda { pendingTaskId = "new"; };
            window.addEventListener("flowline:open-task", onOpenTask);
            window.addEventListener("flowline:new-task", onNewTask);
            timer = window.setInterval(lambda { pollTick() }, POLL_MS);
            onProject = lambda (e: any) { setProjectFilter(str(e.detail or "")) };
            window.addEventListener("flowline:project", onProject);
            onProposal = lambda (e: any) { proposal = currentProposal(); };
            window.addEventListener("flowline:proposal", onProposal);
            onKey = lambda (e: any) {
                t: any = e.target;
                tag = str(t.tagName or "").lower() if t else "";
                typing = tag == "input"
                    or tag == "textarea"
                    or tag == "select"
                    or bool(t and t.isContentEditable);
                if typing or e.metaKey or e.ctrlKey or e.altKey or e.defaultPrevented {
                    return;
                }
                if document.querySelector("[role=menu], [role=listbox]") {
                    return;
                }
                inSheet = bool(t and t.closest and t.closest("[data-task-sheet]"));
                if e.key == "/" and not inSheet {
                    boxes: any = document.querySelectorAll("[data-board-search]");
                    for i in range(int(boxes.length)) {
                        box: any = boxes[i];
                        if box.offsetParent {
                            e.preventDefault();
                            box.focus();
                        }
                    }
                } elif (e.key == "n" or e.key == "N")
                    and not document.querySelector(
                        "[role=dialog][data-state=open]:not([data-beside=true])"
                    )
                {
                    e.preventDefault();
                    pendingTaskId = "new";
                } elif (e.key == "j" or e.key == "J" or e.key == "k" or e.key == "K")
                    and document.querySelector("[data-task-sheet][data-state=open]")
                    and not document.querySelector(
                        "[role=dialog][data-state=open]:not([data-task-sheet])"
                    )
                    and not (t and t.closest and t.closest("[role=combobox]"))
                {
                    e.preventDefault();
                    stepCard(1 if e.key == "j" or e.key == "J" else -1);
                }
            };
            window.addEventListener("keydown", onKey);
            return lambda {
                launch(persistFilters());
                window.removeEventListener("flowline:project", onProject);
                window.removeEventListener("flowline:proposal", onProposal);
                window.removeEventListener("keydown", onKey);
                window.removeEventListener("focus", onFocus);
                window.removeEventListener("flowline:refresh", onRefresh);
                window.removeEventListener("flowline:open-task", onOpenTask);
                window.removeEventListener("flowline:new-task", onNewTask);
                window.clearInterval(timer);
            };
        },
        [],
    );
    useEffect(
        lambda -> any {
            timer: any = 0;
            if ghConnected and webhookLive and not loading {
                timer = window.setTimeout(lambda { drainDeliveries(True) }, DRAIN_MS);
            }
            return lambda {
                if timer {
                    window.clearTimeout(timer);
                }
            };
        },
        [ghConnected, webhookLive, loading, drainTick],
    );
    useEffect(
        lambda -> any {
            timer: any = 0;
            if filtersReady {
                timer = window.setTimeout(lambda { persistFilters() }, SAVE_FILTERS_MS);
            }
            return lambda {
                if timer {
                    window.clearTimeout(timer);
                }
            };
        },
        [filtersReady, activeSet, fAssignee, fCategory, fTag, fEstimate, fPriority, hideDone],
    );

    async def boot {
        info = await loadBoard(True);
        if info["ok"] and int(info["projects"]) == 0 and jacIsLoggedIn() {
            window.location.href = "/setup";
            return;
        }
    }
    async def drainDeliveries(refresh: bool) {
        d: any = document;
        if not d.hidden and not syncing {
            try {
                result = await (root spawn DrainGithubEvents());
                payload = result.reports[0] if result.reports else None;
                if payload and payload["ok"] and int(payload["drained"] or 0) > 0 {
                    webhookLive = True;
                }
                if refresh and payload and payload["ok"] and int(payload["applied"] or 0) > 0 {
                    await refreshTasks();
                }
            } except Exception as e {
                payload = None;
            }
        }
        drainTick = drainTick + 1;
    }
    async def pollTick {
        if ghConnected and not webhookLive {
            await drainDeliveries(False);
        }
        await refreshTasks();
    }
    async def loadAll {
        await loadBoard(True);
    }
    async def reloadAll {
        w: any = window;
        await together([loadAll(), refreshOlder(fProject, fAssignee, fCategory)]);
    }
    async def refreshTasks {
        await loadBoard(False);
    }
    async def loadBoard(withWorkspace: bool) -> dict[str, any] {
        if movesRef.current {
            return {"ok": False, "projects": 0, "connected": ghConnected};
        }
        seq = (loadReqRef.current or 0) + 1;
        loadReqRef.current = seq;
        projectCount = 0;
        connected = ghConnected;
        live = webhookLive;
        paintPages = loading or len(tasks) == 0;
        try {
            fetchedTasks: list[TaskRow] = [];
            olderUnfiltered = 0;
            cats: list[str] = [];
            pageNo = 1;
            more = True;
            gotPage = False;
            pid = pickedRef.current or "";
            wantWorkspace = withWorkspace;
            while more and pageNo <= 20 and loadReqRef.current == seq {
                bResult = await (
                    root spawn BoardSnapshot(
                        page=pageNo,
                        page_size=500,
                        project_id=pid,
                        with_workspace=wantWorkspace and pageNo == 1,
                    )
                );
                data = bResult.reports[0] if bResult.reports else None;
                if not data {
                    more = False;
                } else {
                    gotPage = True;
                    fetchedTasks = fetchedTasks + data.rows;
                    more = data.has_more;
                    olderUnfiltered = data.older;
                    cats = data.categories;
                    if pageNo == 1 {
                        pid = data.project_id;
                        if loadReqRef.current == seq and pickedRef.current != pid {
                            pickedRef.current = pid;
                            fProject = pid;
                            pickProject(pid);
                        }
                    }
                    if wantWorkspace and pageNo == 1 {
                        connected = data.github_connected;
                        live = data.webhook_live;
                        projectCount = len(data.projects);
                        rememberWorkspace(data);
                        if loadReqRef.current == seq {
                            absorbWorkspace(data);
                            kept = [fAssignee, fCategory];
                            if not filtersReady {
                                kept = await takeAccountFilters(data, pid);
                            }
                            await dropStaleFilters(
                                pid, kept[0], kept[1], data.projects, data.members
                            );
                        }
                    }
                    if paintPages and loadReqRef.current == seq and not movesRef.current {
                        tasks = fetchedTasks;
                        loadedProject = pid;
                        knownCategories = cats;
                        loading = False;
                        retrying = False;
                    }
                }
                pageNo = pageNo + 1;
            }
            truncated = more;
            if not movesRef.current and loadReqRef.current == seq {
                tasks = fetchedTasks;
                loadedProject = pid;
                workingTruncated = truncated;
                if gotPage {
                    knownCategories = cats;
                }
                stamp = str(filterRef.current or "");
                parts = stamp.split("|");
                if not stamp or (len(parts) == 3 and parts[1] == "All" and parts[2] == "All") {
                    olderTotal = olderUnfiltered;
                }
            }
            loadFailed = False;
            d = new(Date);
            snapshotRef.current = d.getTime();
            hh = str(d.getHours());
            mm = str(d.getMinutes());
            loadedAt = ("0" + hh if len(hh) < 2 else hh) + ":" + ("0" + mm if len(mm) < 2 else mm);
        } except Exception as e {
            loadFailed = True;
            loading = False;
            retrying = False;
            return {"ok": False, "projects": 0, "connected": connected};
        }
        loading = False;
        retrying = False;
        return {"ok": True, "projects": projectCount, "connected": connected};
    }
    def absorbWorkspace(data: any) {
        members = data.members;
        projects = data.projects;
        steps = data.steps;
        flowName = data.flow_name;
        repos = data.repos;
        roleRows = data.roles;
        filterSets = data.filter_sets;
        ghConnected = data.github_connected;
        webhookLive = data.webhook_live;
        rememberGroups(len(data.steps) if len(data.steps) > 0 else len(STATUSES));
    }
    async def retryLoad {
        if movesRef.current {
            return;
        }
        retrying = True;
        await loadAll();
    }
    async def loadOlder(page: int, pid: str, who: str, cat: str) {
        if olderRef.current or not pid {
            return;
        }
        olderRef.current = True;
        loadingOlder = True;
        stamp = pid + "|" + who + "|" + cat;
        filterRef.current = stamp;
        have: list[TaskRow] = rowsRef.current or [];
        try {
            result = await (
                root spawn ListTasks(
                    scope="older",
                    project_id=pid,
                    assignee_id=who if who != "All" else "",
                    category=cat if cat != "All" else "",
                    page=page,
                    page_size=50,
                )
            );
            got: TaskPage | None = result.reports[0] if result.reports else None;
            if got and filterRef.current == stamp {
                merged = (have + got.rows) if page > 1 else got.rows;
                rowsRef.current = merged;
                olderDone = merged;
                olderPage = got.page;
                olderMore = got.has_more;
                olderTotal = got.total;
            }
        } except Exception as e {
            toast.error("Could not load older completed tasks");
        }
        olderRef.current = False;
        loadingOlder = False;
    }
    async def refreshOlder(pid: str, who: str, cat: str) {
        wanted = olderPage;
        olderDone = [];
        rowsRef.current = [];
        olderPage = 0;
        olderMore = False;
        filterRef.current = pid + "|" + who + "|" + cat;
        if filtersOn(who, cat) {
            olderTotal = -1;
        }
        if showAllDone {
            step = 1;
            while step == 1 or step <= wanted {
                await loadOlder(step, pid, who, cat);
                if step >= 20 {
                    break;
                }
                step = step + 1;
            }
        }
    }
    async def toggleOlder {
        opening = not showAllDone;
        showAllDone = opening;
        if opening and len(olderDone) == 0 {
            await loadOlder(1, fProject, fAssignee, fCategory);
        }
    }
    async def openById(taskId: str) {
        for t in tasks + olderDone {
            if t.id == taskId {
                openEdit(t);
                return;
            }
        }
        try {
            result = await (root spawn GetTask(task_id=taskId));
            found = result.reports[0] if result.reports else None;
            if found {
                openEdit(found);
            }
        } except Exception as e {
            toast.error("Could not open that task");
        }
    }
    async def saveTask(keepOpen: bool = False) -> bool {
        title = form["title"].strip();
        if not title {
            return False;
        }
        project = form["project"];
        if not project {
            toast.error("Pick a project for this task");
            return False;
        }
        fromStep = "";
        for t in tasks {
            if t.id == editingId {
                fromStep = t.step_id;
            }
        }
        refusal = moveRefusal(
            steps,
            form["status"] if len(steps) > 0 else "",
            fromStep if editingId else "",
            form["due_date"],
            form["pr"] if editingId else "",
        );
        if refusal {
            toast.error(refusal);
            return False;
        }
        saving = True;
        shut = False;
        reviewer = form["reviewer"] if form["reviewer"] != "none" else "";
        tagList = [s.strip() for s in form["tags"].split(",") if s.strip()];
        est = parseEstimate(form["estimate"]);
        try {
            if project {
                added = 0;
                for aid in fAssignees {
                    onProject = False;
                    for m in members {
                        if m.id == aid and project in m.project_ids {
                            onProject = True;
                        }
                    }
                    if not onProject {
                        await (root spawn AssignToProject(member_id=aid, project_id=project));
                        added = added + 1;
                        forgetWorkspace();
                    }
                }
                if added > 0 {
                    toast.success("Added " + str(added) + " assignee(s) to the project");
                }
            }
            if editingId {
                saved = await (
                    root spawn UpdateTask(
                        task_id=editingId,
                        title=title,
                        category=form["category"],
                        tags=tagList,
                        estimate=est,
                        priority=form["priority"],
                        status=mappedStatus(form["status"]),
                        step_id=form["status"] if len(steps) > 0 else "",
                        due_date=form["due_date"],
                        start_date=form["start_date"],
                        notes=form["notes"],
                        issue_link=form["issue"].strip(),
                        pr_link=form["pr"].strip(),
                        reviewer_id=reviewer,
                        review_due=form["review_due"],
                        assignee_ids=fAssignees,
                        project_id=project,
                    )
                );
                if len(saved.reports or []) > 0 and saved.reports[0].refused {
                    toast.error(saved.reports[0].refused);
                }
            } else {
                made = await (
                    root spawn CreateTask(
                        title=title,
                        category=form["category"],
                        tags=tagList,
                        estimate=est,
                        priority=form["priority"],
                        status=mappedStatus(form["status"]),
                        step_id=form["status"] if len(steps) > 0 else "",
                        due_date=form["due_date"],
                        start_date=form["start_date"],
                        notes=form["notes"],
                        issue_link=form["issue"].strip(),
                        assignee_ids=fAssignees,
                        project_id=project,
                    )
                );
                if len(made.reports or []) == 0 {
                    toast.error(
                        "Could not create the task. Check the project and the step's rules."
                    );
                    saving = False;
                    return False;
                }
            }
            if keepOpen and switchTo["kind"] {
                openSwitchTarget();
            } else {
                dialogOpen = False;
                switchTo = NO_SWITCH;
                shut = True;
            }
            await reloadAll();
        } except Exception as e {
            toast.error("Failed to save task");
        }
        saving = False;
        return shut;
    }
    async def createTask(another: bool) {
        landing = form["status"];
        shut = await saveTask();
        if another and shut {
            showCreate(landing);
        }
    }
    async def deleteTask {
        if not editingId {
            return;
        }
        saving = True;
        try {
            await (root spawn DeleteTask(task_id=editingId));
            dialogOpen = False;
            switchTo = NO_SWITCH;
            await reloadAll();
        } except Exception as e {
            toast.error("Failed to delete task");
        }
        saving = False;
    }
    def columnKeys -> list[str] {
        keys: list[str] = [];
        if len(steps) > 0 {
            ordered = [st for st in steps];
            ordered.sort(key=lambda (st: StepView) { st.sort_order });
            ordered.sort(key=lambda (st: StepView) { st.x });
            for st in ordered {
                keys.append(st.id);
            }
            return keys;
        }
        for legacy in STATUSES {
            keys.append(legacy);
        }
        return keys;
    }
    def columnLabel(key: str) -> str {
        for st in steps {
            if st.id == key {
                return st.name;
            }
        }
        return key if key in STATUSES else "";
    }
    def columnKind(key: str) -> str {
        for st in steps {
            if st.id == key {
                return st.kind;
            }
        }
        return STATUS_KIND[key] if key in STATUS_KIND else "active";
    }
    def columnColor(key: str) -> str {
        for st in steps {
            if st.id == key {
                return st.color;
            }
        }
        return "";
    }
    def columnKeyOf(t: TaskRow) -> str {
        keys = columnKeys();
        if t.step_id {
            for key in keys {
                if key == t.step_id {
                    return key;
                }
            }
        }
        for key in keys {
            if key == t.status {
                return key;
            }
        }
        kind = STATUS_KIND[t.status] if t.status in STATUS_KIND else "active";
        for key in keys {
            if columnKind(key) == kind {
                return key;
            }
        }
        return keys[0] if keys else "";
    }
    def mappedStatus(key: str) -> str {
        if len(steps) == 0 {
            return key if key in STATUSES else "Backlog";
        }
        kind = columnKind(key);
        return KIND_STATUS[kind] if kind in KIND_STATUS else "In Progress";
    }
    def doneColumnKey -> str {
        for key in columnKeys() {
            if columnKind(key) == "done" {
                return key;
            }
        }
        return "";
    }
    async def moveTo(
        taskId: str,
        columnKey: str,
        anchorId: str = "",
        ahead: bool = False,
        askDetails: bool = True,
    ) {
        onFlowLine = len(steps) > 0;
        label = columnLabel(columnKey);
        if not label {
            return;
        }
        working = [t for t in tasks];
        cameFromHistory = False;
        for t in olderDone {
            if t.id == taskId {
                working.append(t);
                cameFromHistory = True;
            }
        }
        oldKey = "";
        oldLabel = "";
        peak = 0.0;
        positioned = False;
        for t in working {
            if t.id == taskId {
                oldKey = columnKeyOf(t);
                oldLabel = columnLabel(oldKey);
            }
            if anchorId and t.id == anchorId and columnKeyOf(t) == columnKey {
                positioned = True;
            }
            if columnKeyOf(t) == columnKey and t.sort_order > peak {
                peak = t.sort_order;
            }
        }
        if not oldKey or (oldKey == columnKey and not positioned) {
            return;
        }
        reorder = positioned and oldKey == columnKey;
        if onFlowLine {
            for t in working {
                if t.id == taskId {
                    refusal = moveRefusal(steps, columnKey, oldKey, t.due_date, t.pr_link);
                    if refusal {
                        toast.error(refusal);
                        return;
                    }
                }
            }
        }
        landing = mappedStatus(columnKey);
        if dialogOpen and editingId == taskId and not reorder {
            setField("status", columnKey);
            rebased = {**baseForm};
            rebased["status"] = columnKey;
            baseForm = rebased;
        }
        row: list[TaskRow] = [];
        rest: list[TaskRow] = [];
        for t in working {
            if t.id == taskId {
                t.status = landing;
                t.step_id = columnKey if onFlowLine else "";
                if not positioned {
                    t.sort_order = peak + 1024.0;
                }
                row.append(t);
            } else {
                rest.append(t);
            }
        }
        if positioned and len(row) > 0 {
            spliced: list[TaskRow] = [];
            for t in rest {
                if ahead and t.id == anchorId {
                    spliced.append(row[0]);
                }
                spliced.append(t);
                if not ahead and t.id == anchorId {
                    spliced.append(row[0]);
                }
            }
            working = spliced;
        }
        tasks = working;
        olderDone = [t for t in olderDone if t.id != taskId];
        movesRef.current = (movesRef.current or 0) + 1;
        failed = False;
        landed: list[TaskView] = [];
        try {
            beforeId = anchorId if positioned and ahead else "";
            afterId = anchorId if positioned and not ahead else "";
            if onFlowLine {
                result = await (
                    root spawn MoveTask(
                        task_id=taskId, step_id=columnKey, before_id=beforeId, after_id=afterId
                    )
                );
            } else {
                result = await (
                    root spawn MoveTask(
                        task_id=taskId, status=columnKey, before_id=beforeId, after_id=afterId
                    )
                );
            }
            landed = result.reports or [];
        } except Exception as e {
            failed = True;
        }
        movesRef.current = movesRef.current - 1;
        title = "";
        for t in tasks {
            if t.id == taskId {
                title = t.title;
            }
        }
        if failed {
            toast.error("Move failed. Restoring the board.");
            await reloadAll();
            return;
        }
        if len(landed) > 0 and landed[0].refused {
            toast.error(landed[0].refused);
            await reloadAll();
            return;
        }
        handedTo = "";
        if len(landed) > 0 {
            before: list[str] = [];
            for t in tasks {
                if t.id == taskId {
                    before = t.assignee_names;
                }
            }
            after = landed[0].assignee_names;
            if len(after) == 1 and (len(before) != 1 or before[0] != after[0]) {
                handedTo = after[0];
            }
            if dialogOpen and editingId == taskId {
                fAssignees = landed[0].assignee_ids;
                baseAssignees = landed[0].assignee_ids;
            }
            swapped: list[TaskRow] = [];
            for t in tasks {
                if t.id == taskId {
                    swapped.append(landed[0]);
                } else {
                    swapped.append(t);
                }
            }
            tasks = swapped;
        }
        if reorder {
            return;
        }
        if askDetails {
            toast.success(
                "Moved to " + label + (" · " + handedTo if handedTo else ""),
                {
                    "description": title,
                    "action": {"label": "Undo", "onClick": lambda { moveTo(taskId, oldKey) }},
                },
            );
        }
        if cameFromHistory {
            await refreshOlder(fProject, fAssignee, fCategory);
        }
        if askDetails and columnKind(columnKey) in HANDOFF_KINDS {
            mForm = BLANK_MOVE;
            moveStatus = label;
            moveKind = columnKind(columnKey);
            moveTaskTitle = title;
            moveTaskId = taskId;
        }
    }
    async def sheetMove(columnKey: str) {
        if editingId {
            await moveTo(editingId, columnKey, "", False, False);
        }
    }
    async def moveBeside(draggedId: str, targetId: str, ahead: bool) {
        if draggedId == targetId {
            return;
        }
        key = "";
        for t in tasks {
            if t.id == targetId {
                key = columnKeyOf(t);
            }
        }
        if key {
            await moveTo(draggedId, key, targetId, ahead);
        }
    }
    async def arrowMove(t: TaskRow, columnKey: str) {
        if columnKey {
            await moveTo(t.id, columnKey);
        }
    }
    async def setProjectFilter(v: str) {
        if not v or v == pickedRef.current {
            return;
        }
        pickedRef.current = v;
        fProject = v;
        pickProject(v);
        who = fAssignee;
        if who != "All" {
            onProject = False;
            for m in members {
                if m.id == who and v in m.project_ids {
                    onProject = True;
                }
            }
            if not onProject {
                who = "All";
                fAssignee = "All";
            }
        }
        olderTotal = -1;
        await refreshOlder(v, who, fCategory);
        await loadBoard(False);
    }
    async def setAssigneeFilter(v: str) {
        fAssignee = v;
        await refreshOlder(fProject, v, fCategory);
    }
    async def setCategoryFilter(v: str) {
        fCategory = v;
        await refreshOlder(fProject, fAssignee, v);
    }
    def filtersOn(who: str, cat: str) -> bool {
        return who != "All" or cat != "All";
    }
    async def clearFilters {
        boardQuery = "";
        await adoptFilters({}, "", fProject);
    }
    def boardFilters -> dict[str, str] {
        return trimFilters({
            "assignee": fAssignee,
            "priority": fPriority,
            "category": fCategory,
            "tag": fTag,
            "estimate": fEstimate,
            "done": "hide" if hideDone else "show",
        });
    }
    async def adoptFilters(filters: dict[str, str], setId: str, pid: str) -> list[str] {
        who = filterValue(filters, "assignee");
        cat = filterValue(filters, "category");
        fAssignee = who;
        fCategory = cat;
        fPriority = filterValue(filters, "priority");
        fTag = filterValue(filters, "tag");
        fEstimate = filterValue(filters, "estimate");
        hideDone = filterValue(filters, "done") == "hide";
        activeSet = setId;
        await refreshOlder(pid, who, cat);
        return [who, cat];
    }
    async def takeAccountFilters(data: any, pid: str) -> list[str] {
        kept = [fAssignee, fCategory];
        if data.board_saved {
            kept = await adoptFilters(data.board_filters, data.board_set, pid);
            savedRef.current = filterKey(data.board_filters) + "|" + data.board_set;
            name = "";
            for s in data.filter_sets {
                if s.id == data.board_set {
                    name = s.name;
                }
            }
            keepBoardFilters(data.board_filters, data.board_set, name);
        } else {
            savedRef.current = "|";
        }
        filtersReady = True;
        return kept;
    }
    async def dropStaleFilters(
        picked: str, asked: str, cat: str, projectRows: list[Project], memberRows: list[MemberView]
    ) {
        pid = picked;
        who = asked;
        if pid {
            known = False;
            for p in projectRows {
                if jid(p) == pid and p.active {
                    known = True;
                }
            }
            if not known {
                pid = defaultProject(projectRows);
            }
        }
        if who != "All" {
            known = False;
            for m in memberRows {
                if m.id == who and m.active and (not pid or pid in m.project_ids) {
                    known = True;
                }
            }
            if not known {
                who = "All";
            }
        }
        if pid != picked or who != asked {
            pickedRef.current = pid;
            fProject = pid;
            fAssignee = who;
            await refreshOlder(pid, who, cat);
        }
    }
    async def persistFilters {
        if not filtersReady {
            return;
        }
        now = boardFilters();
        stamp = filterKey(now) + "|" + activeSet;
        if stamp == (savedRef.current or "") {
            return;
        }
        savedRef.current = stamp;
        name = "";
        for s in filterSets {
            if s.id == activeSet {
                name = s.name;
            }
        }
        keepBoardFilters(now, activeSet, name);
        try {
            await (root spawn SetBoardFilters(filters=now, set_id=activeSet));
        } except Exception as e {
            savedRef.current = "";
        }
    }
    async def applySet(view: FilterSetView) {
        kept = await adoptFilters(view.filters, view.id, fProject);
        await dropStaleFilters(fProject, kept[0], kept[1], projects, members);
    }
    async def showAllTasks {
        await adoptFilters({}, "", fProject);
    }
    def absorbSet(view: FilterSetView) {
        rows: list[FilterSetView] = [s for s in filterSets if s.id != view.id];
        rows.append(view);
        rows.sort(key=lambda (s: FilterSetView) { s.name.lower(); });
        filterSets = rows;
        activeSet = view.id;
    }
    def dropSet(setId: str) {
        filterSets = [s for s in filterSets if s.id != setId];
        if activeSet == setId {
            activeSet = "";
        }
    }
    def stepCard(delta: int) {
        if not editingId {
            return;
        }
        rows: any = document.querySelectorAll("[data-task-row]");
        at = -1;
        for i in range(int(rows.length)) {
            if str(rows[i].getAttribute("data-task-row")) == editingId {
                at = i;
            }
        }
        to = at + delta;
        if at < 0 or to < 0 or to >= int(rows.length) {
            return;
        }
        row: any = rows[to];
        nextId = str(row.getAttribute("data-task-row"));
        if formDirty() {
            openTaskById(nextId);
            return;
        }
        active: any = document.activeElement;
        if active and active.hasAttribute("data-task-row") {
            row.focus({"preventScroll": True});
        }
        row.scrollIntoView({"block": "nearest"});
        openTaskById(nextId);
    }
    def setField(key: str, value: str) {
        updated = {**form};
        updated[key] = value;
        form = updated;
    }
    def setMoveField(key: str, value: str) {
        updated = {**mForm};
        updated[key] = value;
        mForm = updated;
    }
    def toggleAssignee(memberId: str) {
        if memberId in fAssignees {
            fAssignees = [a for a in fAssignees if a != memberId];
        } else {
            fAssignees = fAssignees + [memberId];
        }
    }
    async def saveMoveInfo {
        saving = True;
        try {
            await (
                root spawn SetMoveInfo(
                    task_id=moveTaskId,
                    reviewer_id=mForm["reviewer"] if mForm["reviewer"] != "none" else "",
                    review_due=mForm["review_due"],
                    pr_link=mForm["pr"].strip(),
                    note=mForm["note"].strip(),
                )
            );
            moveTaskId = "";
            await loadAll();
        } except Exception as e {
            toast.error("Failed to save the handoff details");
        }
        saving = False;
    }
    def openCreate(inKey: str = "") {
        if dialogOpen and not editingId {
            if inKey and inKey in columnKeys() {
                setField("status", inKey);
            }
            field: any = document.querySelector("[data-task-title]");
            if field {
                field.focus();
            }
            switchTo = NO_SWITCH;
            return;
        }
        if formDirty() {
            switchTo = {"kind": "new", "id": "", "key": inKey, "title": ""};
            return;
        }
        showCreate(inKey);
    }
    def openEdit(t: TaskRow) {
        if dialogOpen and editingId == t.id {
            switchTo = NO_SWITCH;
            return;
        }
        if formDirty() {
            switchRow.current = t;
            switchTo = {"kind": "task", "id": t.id, "key": "", "title": t.title};
            return;
        }
        showTask(t);
    }
    def showCreate(inKey: str = "") {
        editingId = "";
        keys = columnKeys();
        landing = inKey if inKey and inKey in keys else (keys[0] if keys else "Backlog");
        firstProject = defaultProject(projects);
        fresh = {**BLANK_TASK, "project": fProject or firstProject, "status": landing};
        form = fresh;
        baseForm = fresh;
        fAssignees = [];
        baseAssignees = [];
        switchTo = NO_SWITCH;
        dialogOpen = True;
    }
    def showTask(t: TaskRow) {
        editingId = t.id;
        fresh = {
            "title": t.title,
            "category": t.category,
            "tags": ", ".join(t.tags),
            "estimate": fmtEstimate(t.estimate) if t.estimate > 0.0 else "",
            "project": t.project_id,
            "priority": t.priority,
            "status": columnKeyOf(t),
            "due_date": t.due_date,
            "start_date": t.start_date,
            "notes": "",
            "issue": t.issue_link,
            "pr": t.pr_link,
            "reviewer": t.reviewer_id or "none",
            "review_due": t.review_due,
        };
        form = fresh;
        baseForm = fresh;
        fAssignees = t.assignee_ids;
        baseAssignees = t.assignee_ids;
        switchTo = NO_SWITCH;
        dialogOpen = True;
    }
    def formDirty -> bool {
        if not dialogOpen {
            return False;
        }
        for k in FORM_KEYS {
            if str(form[k] or "") != str(baseForm[k] or "") {
                return True;
            }
        }
        now: list[str] = [a for a in fAssignees];
        was: list[str] = [a for a in baseAssignees];
        now.sort();
        was.sort();
        return ",".join(now) != ",".join(was);
    }
    async def resolveSwitch(save: bool) {
        if save {
            await saveTask(True);
        } else {
            openSwitchTarget();
        }
    }
    def openSwitchTarget {
        target = switchTo;
        switchTo = NO_SWITCH;
        if target["kind"] == "new" {
            showCreate(target["key"]);
        } elif target["kind"] == "task" {
            row: any = switchRow.current;
            for t in tasks + olderDone {
                if t.id == target["id"] {
                    row = t;
                }
            }
            if row {
                showTask(row);
            }
        }
    }
    def sheetOpenChange(o: bool) {
        dialogOpen = o;
        if not o {
            switchTo = NO_SWITCH;
        }
    }
    def replaceRow(view: TaskView) {
        tasks = [view if t.id == view.id else t for t in tasks];
        olderDone = [view if t.id == view.id else t for t in olderDone];
    }
    def absorbDetails(view: TaskView) {
        if view.id != editingId {
            return;
        }
        updated = {**form};
        updated["notes"] = view.notes;
        form = updated;
        rebased = {**baseForm};
        rebased["notes"] = view.notes;
        baseForm = rebased;
    }
    async def syncGithub {
        if syncing {
            return;
        }
        syncing = True;
        syncNote = "";
        linked = 0;
        added = 0;
        moved = 0;
        scanned = 0;
        failure = "";
        painted = False;
        try {
            rounds = 0;
            more = True;
            while more and rounds < SYNC_ROUNDS {
                rounds = rounds + 1;
                result = await (root spawn SyncGithub());
                forgetWorkspace();
                payload = result.reports[0] if result.reports else None;
                if not payload or not payload["ok"] {
                    failure = str(payload["message"]) if payload else "Sync failed";
                    break;
                }
                linked = int(payload["linked"] or 0);
                added = added + int(payload["auto_added"] or 0);
                moved = moved + int(payload["auto_done"] or 0);
                scanned = scanned + int(payload["scanned"] or 0);
                failure = str(payload["failure"] or "");
                more = bool(payload["has_more"]) and not failure;
                syncNote = "Syncing… " + str(scanned) + " checked";
                if added > 0 and not painted {
                    painted = True;
                    await loadAll();
                }
            }
            await loadAll();
            if failure {
                toast.error(failure);
            } else {
                msg: str = "Synced " + str(linked) + " tasks";
                if added > 0 {
                    msg = msg + " · " + str(added) + " issues added";
                }
                if moved > 0 {
                    msg = msg + " · " + str(moved) + " moved to done";
                }
                toast.success(msg);
            }
        } except Exception as e {
            toast.error("Failed to sync with GitHub");
        }
        syncing = False;
        syncNote = "";
    }
    def openTaskById(tid: str) {
        for t in tasks + olderDone {
            if t.id == tid {
                openEdit(t);
            }
        }
    }
    async def createIssue(repoId: str) {
        if not editingId or not repoId {
            return;
        }
        saving = True;
        try {
            result = await (root spawn CreateIssueFromTask(task_id=editingId, repo_id=repoId));
            payload = result.reports[0] if result.reports else None;
            if payload and payload["ok"] {
                opened = payload["task"];
                toast.success("Opened issue #" + str(opened["gh_issue_number"]));
                await loadAll();
            } else {
                toast.error(str(payload["message"]) if payload else "Could not open the issue");
            }
        } except Exception as e {
            toast.error("Failed to open a GitHub issue");
        }
        saving = False;
    }

    activeMembers = [m for m in members if m.active];
    activeProjects = [p for p in projects if p.active];
    allCategories: list[str] = [c for c in knownCategories];
    for t in tasks + olderDone {
        if t.category and t.category not in allCategories {
            allCategories.append(t.category);
        }
    }
    allCategories = sorted(allCategories);
    allTags: list[str] = [];
    for t in tasks + olderDone {
        for tg in t.tags {
            if tg not in allTags {
                allTags.append(tg);
            }
        }
    }
    allTags = sorted(allTags);
    bq = boardQuery.strip().lower();
    nowFilters = boardFilters();
    boardSets: list[FilterSetView] = [s for s in filterSets if s.page == "board"];

    def matches(t: TaskRow) -> bool {
        issueTail = t.issue_link.split("/")[-1] if t.issue_link else "";
        prTail = t.pr_link.split("/")[-1] if t.pr_link else "";
        hit = not bq
            or bq in t.title.lower()
            or (t.gh_issue_number > 0 and bq in str(t.gh_issue_number))
            or (t.pr_number > 0 and bq in str(t.pr_number))
            or (bool(issueTail) and bq in issueTail.lower())
            or (bool(prTail) and bq in prTail.lower());
        return hit
            and (not fProject or loadedProject != fProject or t.project_id == fProject)
            and (fAssignee == "All" or fAssignee in t.assignee_ids)
            and (fCategory == "All" or t.category == fCategory)
            and (fTag == "All" or fTag in t.tags)
            and (fPriority == "All" or t.priority == fPriority)
            and (
                fEstimate == "All"
                or (fEstimate == "yes" and t.estimate > 0.0)
                or (fEstimate == "no" and t.estimate <= 0.0)
            );
    }

    colKeys = columnKeys();
    doneKey = doneColumnKey();
    today = todayIso();
    nothingLoaded = loadFailed and len(steps) == 0 and len(tasks) == 0;
    noFlowLine = not nothingLoaded and len(steps) == 0 and len(tasks) == 0;

    visible = [t for t in tasks if matches(t) and (not hideDone or t.status != "Done")];
    recentDone = [t for t in visible if doneKey and columnKeyOf(t) == doneKey];
    olderShown = [t for t in olderDone if showAllDone and not hideDone and matches(t)];
    editingIssueNumber = 0;
    editingPrState = "";
    famRows: list[TaskRow] = [];
    famTotal: int = 0;
    famDone: int = 0;
    famParentId: str = "";
    famParentLabel: str = "";
    for t in tasks + olderDone {
        if t.id == editingId {
            editingIssueNumber = t.gh_issue_number;
            editingPrState = t.pr_state;
            famTotal = t.gh_sub_total;
            famDone = t.gh_sub_done;
            if t.gh_sub_total > 0 {
                for kid in tasks + olderDone {
                    if (
                        kid.gh_parent_number > 0
                        and kid.gh_parent_repo == t.gh_repo
                        and kid.gh_parent_number == t.gh_issue_number
                    ) {
                        famRows.append(kid);
                    }
                }
            }
            if t.gh_parent_number > 0 {
                for pt in tasks + olderDone {
                    if (
                        pt.gh_repo == t.gh_parent_repo and pt.gh_issue_number == t.gh_parent_number
                    ) {
                        famParentId = pt.id;
                        famParentLabel = "#" + str(pt.gh_issue_number) + " · " + pt.title;
                    }
                }
            }
        }
    }
    colLabels: list[str] = [columnLabel(k) for k in colKeys];
    colColors: list[str] = [];
    groupRows: list[list[TaskRow]] = [];
    groupCounts: list[int] = [];
    groupOverdue: list[int] = [];
    for key in colKeys {
        kind = columnKind(key);
        colColors.append(
            columnColor(key) or (KIND_COLORS[kind] if kind in KIND_COLORS else "slate")
        );
        rows: list[TaskRow] = (recentDone + olderShown)
            if key == doneKey
            else [t for t in visible if columnKeyOf(t) == key];
        groupRows.append(rows);
        groupCounts.append(len(rows));
        late = 0;
        if key != doneKey {
            for t in rows {
                if dueTone(t.due_date, t.status, today) == "overdue" {
                    late = late + 1;
                }
            }
        }
        groupOverdue.append(late);
    }
    route: dict[str, any] = {
        "keys": colKeys,
        "labels": colLabels,
        "colors": colColors,
        "steps": steps,
    };
    shownCount = len(visible) + len(olderShown);
    selectedId = editingId if dialogOpen else "";
    editingCreated = "";
    editingUpdated = "";
    for t in tasks + olderDone {
        if t.id == editingId {
            editingCreated = t.created_at;
            editingUpdated = t.updated_at;
        }
    }
    switchLabel = "";
    if switchTo["kind"] == "task" {
        switchLabel = "“" + switchTo["title"] + "”";
    } elif switchTo["kind"] == "new" {
        switchLabel = "a new task";
    }
    anyFilter = (
        fAssignee != "All"
        or fPriority != "All"
        or fCategory != "All"
        or fTag != "All"
        or fEstimate != "All"
        or bool(boardQuery.strip())
    );
    hiddenByFilters = len(tasks) - len(visible);
    colKinds: list[str] = [columnKind(k) for k in colKeys];
    colOwners: list[str] = [];
    colAi: list[list[str]] = [];
    for k in colKeys {
        owner = "";
        ai: list[str] = [];
        for s in steps {
            if s.id == k {
                owner = s.owner;
                ai = s.ai;
            }
        }
        colOwners.append(owner);
        colAi.append(ai);
    }
    proposalKey = "";
    projectName = "";
    for p in activeProjects {
        if jid(p) == fProject {
            projectName = p.name;
        }
    }
    if proposal and (not proposal.project or proposal.project == projectName) {
        proposalKey = colKeys[0] if len(colKeys) > 0 else "";
        for k in colKeys {
            if proposal.status
                and mappedStatus(k) == proposal.status
                and proposalKey == colKeys[0]
            {
                proposalKey = k;
            }
        }
    }

    def askAgain {
        w: any = window;
        w.dispatchEvent(new(w.CustomEvent, "flowline:ask", {"detail": {}}));
    }

    def expandAll {
        closed = [];
        doneOpen = True;
    }

    def collapseAll {
        closed = [k for k in colKeys if k != doneKey];
        doneOpen = False;
    }

    def isOpen(key: str) -> bool {
        return doneOpen if key == doneKey else key not in closed;
    }

    def toggleGroup(key: str) {
        if key == doneKey {
            doneOpen = not doneOpen;
        } elif key in closed {
            closed = [k for k in closed if k != key];
        } else {
            closed = closed + [key];
        }
    }

    return <div className="flex min-w-0 flex-col gap-3">
        <ProjectHead
            projects={activeProjects}
            project={fProject}
            view="board"
            actions={<BoardActions ghConnected={ghConnected} syncing={syncing} syncNote={syncNote} busy={loading} onSync={syncGithub} onNew={lambda { openCreate(""); }} />}
        >
            <LineBar
                name={flowName}
                keys={colKeys}
                labels={colLabels}
                kinds={colKinds}
                colors={colColors}
                counts={groupCounts}
                ai={[len(a) > 0 for a in colAi]}
            />
        </ProjectHead>
        {
            if workingTruncated and not loading {
                <div
                    key="truncated"
                    className="rounded-xl bg-warning/10 px-3 py-2 text-xs text-warning"
                    role="status"
                >
                    More open work than the board loads at once, so some tasks are missing. Narrow the filters, or archive what is finished.
                </div>
            }
        }
        {
            if loadFailed and not nothingLoaded and not loading {
                <StaleDataStrip
                    key="stale"
                    since={loadedAt}
                    onRetry={retryLoad}
                    retrying={retrying}
                />
            }
        }
        <Reveal ready={not loading} frame={<BoardSkeleton />} className="min-w-0">
            {
                if nothingLoaded {
                    <LoadFailed
                        key="failed"
                        title="Could not load the board"
                        onRetry={retryLoad}
                        retrying={retrying}
                    />
                } elif noFlowLine {
                    <NoFlowLine key="noflowline" />
                } else {
                    <div key="board" className="flex min-w-0 flex-col gap-3">
                        <div
                            data-board-toolbar="true"
                            className="flex flex-wrap items-center gap-2"
                        >
                            <FilterBar
                                members={activeMembers}
                                project={fProject}
                                assignee={fAssignee}
                                category={fCategory}
                                hideDone={hideDone}
                                onAssignee={setAssigneeFilter}
                                onCategory={setCategoryFilter}
                                onHideDone={lambda { hideDone = not hideDone; }}
                                categories={allCategories}
                                tags={allTags}
                                tag={fTag}
                                estimate={fEstimate}
                                onTag={lambda (v: str) { fTag = v; }}
                                onEstimate={lambda (v: str) { fEstimate = v; }}
                                priority={fPriority}
                                onPriority={lambda (v: str) { fPriority = v; }}
                                query={boardQuery}
                                onQuery={lambda (v: str) { boardQuery = v; }}
                                onClear={clearFilters}
                                shownCount={shownCount}
                                hiddenCount={hiddenByFilters}
                                hideEmpty={hideEmpty}
                                onHideEmpty={lambda { hideEmpty = not hideEmpty; }}
                                onExpandAll={expandAll}
                                onCollapseAll={collapseAll}
                                sets={<FilterSetMenu sets={boardSets} activeId={activeSet} filters={nowFilters} members={members} onApply={applySet} onAll={showAllTasks} onSaved={absorbSet} onDeleted={dropSet} lastName={lastSetName} />}
                            />
                        </div>
                        {
                            if anyFilter and shownCount == 0 {
                                <FilteredEmpty
                                    key="none"
                                    hidden={hiddenByFilters}
                                    onClear={clearFilters}
                                />
                            }
                        }
                        <div className="board-rows flex min-w-0 flex-col gap-3">
                            {
                                if not (anyFilter and shownCount == 0) {
                                    <ColumnHeads key="heads" />
                                }
                            }
                            <div className="flex flex-col gap-2">
                                {
                                    for (ci, key) in enumerate(colKeys) {
                                        <>
                                            {
                                                if (not hideEmpty)
                                                    or groupCounts[ci] > 0
                                                    or key == doneKey
                                                {
                                                    <StepGroup
                                                        key={key}
                                                        columnKey={key}
                                                        label={colLabels[ci]}
                                                        kind={columnKind(key)}
                                                        color={colColors[ci]}
                                                        tasks={groupRows[ci]}
                                                        owner={colOwners[ci]}
                                                        ai={colAi[ci]}
                                                        proposal={<ProposalRow title={proposal.title} assignee={proposal.assignee} due={proposal.due_date} moving={proposal.kind == "move_task"} onOpenAsk={askAgain} /> if key == proposalKey and proposal else None}
                                                        open={isOpen(key)}
                                                        overdue={groupOverdue[ci]}
                                                        today={today}
                                                        selectedId={selectedId}
                                                        doneKey={doneKey}
                                                        route={route}
                                                        onToggle={lambda { toggleGroup(key); }}
                                                        onOpen={openEdit}
                                                        onMove={arrowMove}
                                                        onDropTask={lambda (taskId: str, columnKey: str) { moveTo(taskId, columnKey) }}
                                                        onDropBeside={moveBeside}
                                                        onAdd={openCreate if key != doneKey else None}
                                                        empty={"Done tasks are hidden" if hideDone and key == doneKey else "No tasks here"}
                                                        footer={<OlderDone total={olderTotal if not hideDone else 0} showing={showAllDone and not hideDone} shown={len(olderShown)} more={olderMore} loading={loadingOlder} onToggle={toggleOlder} onMore={lambda { loadOlder(olderPage + 1, fProject, fAssignee, fCategory) }} /> if key == doneKey else None}
                                                    />
                                                }
                                            }
                                        </>
                                    }
                                }
                            </div>
                        </div>
                    </div>
                }
            }
        </Reveal>
        <NewTaskDialog
            open={dialogOpen and not editingId}
            form={form}
            projects={activeProjects}
            members={activeMembers}
            saving={saving}
            columnKeys={colKeys}
            columnLabels={colLabels}
            colors={colColors}
            assignees={fAssignees}
            categories={allCategories}
            onField={setField}
            onToggleAssignee={toggleAssignee}
            onOpenChange={sheetOpenChange}
            onCreate={createTask}
        />
        <TaskDialog
            open={dialogOpen and bool(editingId)}
            editing={bool(editingId)}
            form={form}
            projects={activeProjects}
            members={activeMembers}
            saving={saving}
            onField={setField}
            onOpenChange={sheetOpenChange}
            onSave={lambda { saveTask() }}
            onDelete={deleteTask}
            categories={allCategories}
            columnKeys={colKeys}
            columnLabels={colLabels}
            handoffKeys={[k for k in colKeys if columnKind(k) in HANDOFF_KINDS]}
            assignees={fAssignees}
            onToggleAssignee={toggleAssignee}
            repos={repos}
            ghConnected={ghConnected}
            ghIssueNumber={editingIssueNumber}
            onCreateIssue={createIssue}
            steps={steps}
            roles={roleRows}
            family={famRows}
            familyTotal={famTotal}
            familyDone={famDone}
            parentTaskId={famParentId}
            parentLabel={famParentLabel}
            onOpenTask={openTaskById}
            taskId={editingId}
            onLoaded={absorbDetails}
            onChecklist={replaceRow}
            onMove={sheetMove}
            createdAt={editingCreated}
            historyKey={editingUpdated}
            prState={editingPrState}
            beside={True}
            topAnchor="[data-board-toolbar]"
            switchLabel={switchLabel}
            onSwitch={resolveSwitch}
            onStay={lambda { switchTo = NO_SWITCH; }}
        />
        <MoveDialog
            open={bool(moveTaskId)}
            status={moveStatus}
            kind={moveKind}
            taskTitle={moveTaskTitle}
            members={activeMembers}
            form={mForm}
            saving={saving}
            onField={setMoveField}
            onOpenChange={lambda (o: bool) {
                if not o {
                    moveTaskId = "";
                }
            }}
            onSave={saveMoveInfo}
            taskId={moveTaskId}
        />
    </div>;
}
