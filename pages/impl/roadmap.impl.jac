impl page -> JsxPage {
    has windowStart: str = shiftIso(mondayOf(todayIso()), -7 * LEAD_WEEKS),
        fProject: str = currentProject(),
        data: any = None,
        loading: bool = True,
        failed: bool = False,
        projects: list[Project] = cachedProjects(),
        shared: bool = False,
        members: list[MemberView] = [],
        steps: list[StepView] = [],
        roleRows: list[RoleView] = [],
        taskOpen: bool = False,
        editTaskId: str = "",
        taskForm: dict[str, str] = BLANK_TASK,
        taskAssignees: list[str] = [],
        taskSaving: bool = False,
        reqRef: Ref[any] = Ref();

    async can with entry {
        await loadShared();
    }

    async can with (windowStart, fProject) entry {
        await loadRoadmap();
    }
    useEffect(
        lambda -> any {
            onProject = lambda (e: any) {
                fProject = str(e.detail or "") or defaultProject(projects);
            };
            window.addEventListener("flowline:project", onProject);
            return lambda { window.removeEventListener("flowline:project", onProject); };
        },
        [],
    );

    async def loadShared {
        ws = await loadWorkspace();
        rows: list[Project] = ws["projects"];
        projects = rows;
        members = ws["members"];
        steps = ws["steps"];
        roleRows = ws["roles"];
        shared = True;
        picked = fProject;
        known = False;
        for p in rows {
            if p.active and jid(p) == picked {
                known = True;
            }
        }
        if not known {
            picked = defaultProject(rows);
            fProject = picked;
        }
        if not picked {
            loading = False;
        }
    }
    async def loadRoadmap {
        if not fProject {
            return;
        }
        seq = (reqRef.current or 0) + 1;
        reqRef.current = seq;
        loading = True;
        try {
            result = await (
                root spawn RoadmapSnapshot(
                    from_date=windowStart,
                    to_date=shiftIso(windowStart, WEEKS * 7 - 1),
                    project_id=fProject,
                )
            );
            if reqRef.current == seq {
                data = result.reports[0] if result.reports else None;
                failed = False;
            }
        } except Exception {
            if reqRef.current == seq {
                failed = True;
            }
        }
        if reqRef.current == seq {
            loading = False;
        }
    }
    def stepWindow(weeksDelta: int) {
        windowStart = shiftIso(windowStart, 7 * weeksDelta);
    }
    def goToday {
        windowStart = shiftIso(mondayOf(todayIso()), -7 * LEAD_WEEKS);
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
    def columnKind(key: str) -> str {
        for st in steps {
            if st.id == key {
                return st.kind;
            }
        }
        return STATUS_KIND[key] if key in STATUS_KIND else "active";
    }
    def columnKeyOf(t: TaskRow, keys: list[str]) -> str {
        if t.step_id and t.step_id in keys {
            return t.step_id;
        }
        if t.status in keys {
            return t.status;
        }
        kind = STATUS_KIND[t.status] if t.status in STATUS_KIND else "active";
        for key in keys {
            if columnKind(key) == kind {
                return key;
            }
        }
        return keys[0] if len(keys) > 0 else "";
    }
    def stepGroups(keys: list[str]) -> list[dict[str, any]] {
        shown: list[TaskRow] = data["rows"] if data else [];
        firsts: list[str] = data["starts"] if data else [];
        lasts: list[str] = data["ends"] if data else [];
        byKey: dict[str, list[dict[str, any]]] = {};
        for (i, row) in enumerate(shown) {
            k = columnKeyOf(row, keys);
            if k not in byKey {
                byKey[k] = [];
            }
            byKey[k].append({"t": row, "first": firsts[i], "last": lasts[i]});
        }
        out: list[dict[str, any]] = [];
        for k in keys {
            if k in byKey {
                kind = columnKind(k);
                name = k;
                color = KIND_COLORS[kind] if kind in KIND_COLORS else "slate";
                for step in steps {
                    if step.id == k {
                        name = step.name;
                        color = colorKey(step.color);
                    }
                }
                out.append({
                    "key": k,
                    "name": name,
                    "color": color,
                    "kind": kind,
                    "items": byKey[k],
                });
            }
        }
        return out;
    }
    def mappedStatus(key: str) -> str {
        if len(steps) == 0 {
            return key if key in STATUSES else "Backlog";
        }
        kind = columnKind(key);
        return KIND_STATUS[kind] if kind in KIND_STATUS else "In Progress";
    }
    def openTask(tid: str) {
        keys = columnKeys();
        shown: list[TaskRow] = data["rows"] if data else [];
        for t in shown {
            if t.id == tid {
                editTaskId = t.id;
                taskForm = {
                    "title": t.title,
                    "category": t.category,
                    "tags": ", ".join(t.tags),
                    "estimate": fmtEstimate(t.estimate) if t.estimate > 0.0 else "",
                    "project": t.project_id,
                    "priority": t.priority,
                    "status": columnKeyOf(t, keys),
                    "due_date": t.due_date,
                    "start_date": t.start_date,
                    "notes": "",
                    "issue": t.issue_link,
                    "pr": t.pr_link,
                    "reviewer": t.reviewer_id or "none",
                    "review_due": t.review_due,
                };
                taskAssignees = t.assignee_ids;
                taskOpen = True;
            }
        }
    }
    def closeTask(isOpen: bool) {
        taskOpen = isOpen;
        if not isOpen {
            tid = editTaskId;
            window.setTimeout(
                lambda {
                    row: any = document.querySelector('[data-task-card="' + tid + '"]');
                    if row {
                        row.focus({"preventScroll": True});
                    }
                },
                0,
            );
        }
    }
    def replaceRow(view: TaskView) {
        if data {
            shown: list[TaskRow] = data["rows"];
            data = {**data, "rows": [view if t.id == view.id else t for t in shown]};
        }
    }
    def absorbDetails(view: TaskView) {
        if view.id != editTaskId {
            return;
        }
        updated = {**taskForm};
        updated["notes"] = view.notes;
        taskForm = updated;
    }
    def setTaskField(key: str, value: str) {
        updated = {**taskForm};
        updated[key] = value;
        taskForm = updated;
    }
    def toggleTaskAssignee(memberId: str) {
        if memberId in taskAssignees {
            taskAssignees = [a for a in taskAssignees if a != memberId];
        } else {
            taskAssignees = taskAssignees + [memberId];
        }
    }
    async def saveTask {
        title = taskForm["title"].strip();
        if not title or not editTaskId {
            return;
        }
        project = taskForm["project"];
        if not project {
            toast.error("Pick a project for this task");
            return;
        }
        fromStep = "";
        for t in (data["rows"] if data else []) {
            if t.id == editTaskId {
                fromStep = t.step_id;
            }
        }
        refusal = moveRefusal(
            steps,
            taskForm["status"] if len(steps) > 0 else "",
            fromStep,
            taskForm["due_date"],
            taskForm["pr"],
        );
        if refusal {
            toast.error(refusal);
            return;
        }
        taskSaving = True;
        reviewer = taskForm["reviewer"] if taskForm["reviewer"] != "none" else "";
        try {
            added = 0;
            for aid in taskAssignees {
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
                mResult = await (root spawn ListMembers());
                members = mResult.reports[0] if mResult.reports else members;
            }
            saved = await (
                root spawn UpdateTask(
                    task_id=editTaskId,
                    title=title,
                    category=taskForm["category"],
                    tags=[s.strip() for s in taskForm["tags"].split(",") if s.strip()],
                    estimate=parseEstimate(taskForm["estimate"]),
                    priority=taskForm["priority"],
                    status=mappedStatus(taskForm["status"]),
                    step_id=taskForm["status"] if len(steps) > 0 else "",
                    due_date=taskForm["due_date"],
                    start_date=taskForm["start_date"],
                    notes=taskForm["notes"],
                    issue_link=taskForm["issue"].strip(),
                    pr_link=taskForm["pr"].strip(),
                    reviewer_id=reviewer,
                    review_due=taskForm["review_due"],
                    assignee_ids=taskAssignees,
                    project_id=project,
                )
            );
            closeTask(False);
            if len(saved.reports or []) > 0 and saved.reports[0].refused {
                toast.error(saved.reports[0].refused);
            }
            await loadRoadmap();
        } except Exception {
            toast.error("Failed to save task");
        }
        taskSaving = False;
    }
    async def deleteTask {
        if not editTaskId {
            return;
        }
        taskSaving = True;
        try {
            await (root spawn DeleteTask(task_id=editTaskId));
            closeTask(False);
            await loadRoadmap();
        } except Exception {
            toast.error("Failed to delete task");
        }
        taskSaving = False;
    }

    today = todayIso();
    windowEnd = shiftIso(windowStart, WEEKS * 7 - 1);
    rows: list[TaskRow] = data["rows"] if data else [];
    unscheduled = int(data["unscheduled"]) if data else 0;
    late = 0;
    for t in rows {
        if dueTone(t.due_date, t.status, today) == "overdue" {
            late += 1;
        }
    }
    summary = str(len(rows)) + " scheduled";
    if late > 0 {
        summary = summary + ", " + str(late) + " past due";
    }
    activeProjects = [p for p in projects if p.active];
    activeMembers = [m for m in members if m.active];
    projectName = "";
    for p in activeProjects {
        if jid(p) == fProject {
            projectName = p.name;
        }
    }
    emptyText = "Nothing in " + (projectName or "this project") + " is scheduled in these weeks.";
    emptyAction = "new";
    if not fProject {
        emptyText = "The roadmap shows one project's tasks. Add a project to start.";
        emptyAction = "project";
    } elif not (today >= windowStart and today <= windowEnd) {
        emptyAction = "today";
    } elif unscheduled > 0 {
        emptyText = (
            "1 open task has" if unscheduled == 1 else str(unscheduled) + " open tasks have"
        )
            + " no dates yet. Dates are set in the task sheet on the board.";
        emptyAction = "board";
    }
    taskCreated = "";
    taskUpdated = "";
    taskPrState = "";
    for t in rows {
        if t.id == editTaskId {
            taskCreated = t.created_at;
            taskUpdated = t.updated_at;
            taskPrState = t.pr_state;
        }
    }
    colKeys = columnKeys();
    groups = stepGroups(colKeys);
    colLabels: list[str] = [];
    handoffKeys: list[str] = [];
    colKinds: list[str] = [];
    colColors: list[str] = [];
    colCounts: list[int] = [];
    colAi: list[bool] = [];
    lineCounts: dict[str, any] = data["counts"] if data else {};
    for key in colKeys {
        label = key;
        keyKind = columnKind(key);
        tint = KIND_COLORS[keyKind] if keyKind in KIND_COLORS else "slate";
        runsAi = False;
        for st in steps {
            if st.id == key {
                label = st.name;
                tint = colorKey(st.color);
                runsAi = len(st.ai) > 0;
            }
        }
        colLabels.append(label);
        colKinds.append(keyKind);
        colColors.append(tint);
        colCounts.append(int(lineCounts[key]) if key in lineCounts else 0);
        colAi.append(runsAi);
        if keyKind in HANDOFF_KINDS {
            handoffKeys.append(key);
        }
    }

    def loadFrame -> JsxElement {
        return <div key="sk" aria-busy="true">
            <RoadmapTimeline
                fromDate={windowStart}
                weeks={WEEKS}
                today={today}
                groups={[]}
                onOpen={openTask}
                placeholder={8}
            />
        </div>;
    }

    return <div className="flex min-w-0 flex-col gap-3">
        <ProjectHead projects={activeProjects} project={fProject} view="roadmap">
            <div className="min-h-[30px]">
                {
                    if shared and fProject {
                        <LineBar
                            key="line"
                            name="Flow line"
                            keys={colKeys}
                            labels={colLabels}
                            kinds={colKinds}
                            colors={colColors}
                            counts={colCounts}
                            ai={colAi}
                        />
                    }
                }
            </div>
        </ProjectHead>
        <RoadmapToolbar
            rangeLabel={prettyDay(windowStart) + " to " + prettyDay(windowEnd) + ", twelve weeks"}
            onEarlier={lambda { stepWindow(-STEP_WEEKS); }}
            onToday={goToday}
            onLater={lambda { stepWindow(STEP_WEEKS); }}
            summary={summary if data else ""}
            undated={unscheduled}
            busy={loading and bool(data)}
        />
        <Reveal ready={bool(data) or not loading} frame={loadFrame()}>
            {
                if failed and not data {
                    <LoadFailed
                        key="failed"
                        title="Could not load the roadmap"
                        onRetry={loadRoadmap}
                    />
                } elif len(rows) == 0 {
                    <RoadmapEmpty
                        key="empty"
                        text={emptyText}
                        action={emptyAction}
                        onToday={goToday}
                        busy={loading}
                    />
                } else {
                    <div key="body" className="flex min-w-0 flex-col gap-3" aria-busy={loading}>
                        <RoadmapTimeline
                            fromDate={windowStart}
                            weeks={WEEKS}
                            today={today}
                            groups={groups}
                            onOpen={openTask}
                        />
                        {
                            if bool(data["truncated"]) {
                                <RoadmapNotes key="notes" shown={len(rows)} />
                            }
                        }
                    </div>
                }
            }
        </Reveal>
        <TaskDialog
            open={taskOpen}
            editing={True}
            form={taskForm}
            projects={activeProjects}
            members={activeMembers}
            saving={taskSaving}
            onField={setTaskField}
            onOpenChange={closeTask}
            onSave={saveTask}
            onDelete={deleteTask}
            columnKeys={colKeys}
            columnLabels={colLabels}
            handoffKeys={handoffKeys}
            assignees={taskAssignees}
            onToggleAssignee={toggleTaskAssignee}
            steps={steps}
            roles={roleRows}
            taskId={editTaskId}
            onLoaded={absorbDetails}
            onChecklist={replaceRow}
            createdAt={taskCreated}
            historyKey={taskUpdated}
            prState={taskPrState}
        />
    </div>;
}
