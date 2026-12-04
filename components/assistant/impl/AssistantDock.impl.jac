impl isoDaysAgo(back: int) -> str {
    d = new(Date);
    d.setDate(d.getDate() - back);
    shifted = new(Date, d.getTime() - d.getTimezoneOffset() * 60000);
    return shifted.toISOString()[:10];
}

impl announceRefresh {
    w: any = window;
    w.dispatchEvent(new(w.CustomEvent, "flowline:refresh"));
}

impl noteSection(title: str, items: any) -> list[str] {
    if not items or len(items) == 0 {
        return [];
    }
    out: list[str] = [title + ":"];
    for it in items {
        out.append("  - " + it);
    }
    out.append("");
    return out;
}

impl citeOrder(d: dict[str, any]) -> int {
    return d["at"] as int;
}

impl citeLength(t: any) -> int {
    return 0 - len(str(t.title).strip());
}

impl isWordChar(ch: str) -> bool {
    return ch.lower() != ch.upper() or ch in "0123456789";
}

impl findTitle(hay: str, needle: str, taken: list[dict[str, int]]) -> int {
    at = hay.find(needle);
    while at >= 0 {
        end = at + len(needle);
        before = hay[at - 1] if at > 0 else " ";
        after = hay[end] if end < len(hay) else " ";
        free = not isWordChar(before) and not isWordChar(after);
        for span in taken {
            if at < (span["to"] as int) and end > (span["from"] as int) {
                free = False;
            }
        }
        if free {
            return at;
        }
        at = hay.find(needle, at + 1);
    }
    return -1;
}

impl AssistantDock(
    open: bool = False,
    onOpenChange: Callable[[bool], any] = None,
    docked: bool = False,
    narrow: bool = False,
) -> JsxElement {
    has turns: list[dict[str, any]] = [],
        draft: str = "",
        busy: bool = False,
        listening: bool = False,
        logRef: Ref[any] = Ref(),
        inputRef: Ref[any] = Ref(),
        panelRef: Ref[any] = Ref();

    location = useLocation();
    useEffect(
        lambda {
            el = logRef.current;
            if el {
                el.scrollTop = el.scrollHeight;
            }
        },
        [turns, busy, open],
    );
    useEffect(
        lambda -> any {
            timer: any = 0;
            if open and docked {
                timer = window.setTimeout(lambda { focusComposer(); }, 30);
            }
            onKey = lambda (e: any) {
                doc: any = document;
                panel: any = panelRef.current;
                if docked
                    and open
                    and e.key == "Escape"
                    and panel
                    and panel.contains(doc.activeElement)
                {
                    closePanel();
                }
            };
            window.addEventListener("keydown", onKey);
            return lambda {
                window.removeEventListener("keydown", onKey);
                if timer {
                    window.clearTimeout(timer);
                }
            };
        },
        [open, docked],
    );
    useEffect(
        lambda -> any {
            onAsk = lambda (e: any) {
                question = str(e.detail.question or "") if e.detail else "";
                if question {
                    launch(quick("ask", question));
                } elif e.detail and e.detail.standup {
                    launch(quick("note", "today"));
                }
                window.setTimeout(lambda { focusComposer(); }, 30);
            };
            window.addEventListener("flowline:ask", onAsk);
            return lambda { window.removeEventListener("flowline:ask", onAsk); };
        },
        [],
    );

    async def send {
        text = draft.strip();
        if not text or busy {
            return;
        }
        draft = "";
        await quick("message", text);
    }
    async def quick(kind: str, value: str) {
        if busy {
            return;
        }
        busy = True;
        fromDate = isoDaysAgo(6);
        toDate = isoDaysAgo(0);
        label = value;
        if kind == "note" {
            label = "Write the standup note for " + value;
            if value == "today" {
                fromDate = toDate;
            }
        }
        history = turns + [{"role": "user", "kind": "text", "text": label}];
        turns = history;
        unavailable = "The assistant is not available right now. Try again in a moment.";
        reply: dict[str, any] = {"role": "assistant", "kind": "error", "text": unavailable};
        try {
            if kind == "note" {
                noteRun = await (
                    root spawn WriteStandup(period=value, from_date=fromDate, to_date=toDate)
                );
                note = noteRun.reports[0] if noteRun.reports else None;
                if note {
                    noteText = " ".join(
                        note.shipped + note.in_flight + note.blocked + note.needs_attention
                    );
                    cites = await citeTasks(noteText);
                    reply = {"role": "assistant", "kind": "note", "note": note, "cites": cites};
                } else {
                    reply = {"role": "assistant", "kind": "error", "text": unavailable};
                }
            } elif kind == "message" {
                msgRun = await (
                    root spawn AskOrPropose(message=value, from_date=fromDate, to_date=toDate)
                );
                said: any = msgRun.reports[0] if msgRun.reports else None;
                if said and said.kind == "change" {
                    reply = {
                        "role": "assistant",
                        "kind": "proposal",
                        "proposal": said.proposal,
                        "state": "",
                    };
                    showProposal(said.proposal);
                } elif said and said.text {
                    cites = await citeTasks(said.text);
                    reply = {
                        "role": "assistant",
                        "kind": "text",
                        "text": said.text,
                        "cites": cites,
                    };
                }
            } else {
                askRun = await (
                    root spawn AskAssistant(question=value, from_date=fromDate, to_date=toDate)
                );
                answer = askRun.reports[0] if askRun.reports else "";
                if answer {
                    cites = await citeTasks(answer);
                    reply = {"role": "assistant", "kind": "text", "text": answer, "cites": cites};
                }
            }
        } except Exception as e {
            reply = {"role": "assistant", "kind": "error", "text": unavailable};
        }
        turns = history + [reply];
        busy = False;
    }
    async def citeTasks(text: str) -> list[dict[str, str]] {
        hay = text.lower();
        found: list[dict[str, any]] = [];
        taken: list[dict[str, int]] = [];
        try {
            run = await (root spawn ListTaskTitles());
            pool: list[TaskTitle] = run.reports[0] if run.reports else [];
            for t in sorted(pool, key=citeLength) {
                title = t.title.strip();
                needle = title.lower();
                where = findTitle(hay, needle, taken) if len(title) >= MIN_CITE else -1;
                if where >= 0 {
                    taken.append({"from": where, "to": where + len(needle)});
                    found.append({"id": t.id, "title": title, "at": where});
                }
            }
        } except Exception as e {
            return [];
        }
        ordered = sorted(found, key=citeOrder);
        out: list[dict[str, str]] = [];
        for f in ordered[:MAX_CITES] {
            out.append({"id": f["id"], "title": f["title"]});
        }
        return out;
    }
    async def applyProposal(index: int) {
        if busy or index >= len(turns) {
            return;
        }
        p: any = turns[index]["proposal"];
        busy = True;
        where = "";
        try {
            if p.kind == "move_task" {
                wanted = p.title.lower().strip();
                found = await (root spawn ListTasks(scope="all", q=wanted, page_size=5));
                page: TaskPage | None = found.reports[0] if found.reports else None;
                hits = page.rows if page else [];
                taskId = hits[0].id if len(hits) > 0 and wanted else "";
                if not taskId {
                    toast.error("No task called \"" + p.title + "\" on the board");
                    busy = False;
                    return;
                }
                await (root spawn MoveTask(task_id=taskId, status=p.status or "In Progress"));
            } else {
                mResult = await (root spawn ListMembers());
                pResult = await (root spawn ListProjects());
                people = mResult.reports[0] if mResult.reports else [];
                projects = pResult.reports[0] if pResult.reports else [];
                projectId = "";
                for pr in projects {
                    if pr.active and pr.name == p.project {
                        projectId = jid(pr);
                        where = " · " + pr.name;
                    }
                }
                if not projectId {
                    for pr in projects {
                        if pr.active and not projectId {
                            projectId = jid(pr);
                            where = " · " + pr.name;
                        }
                    }
                }
                if not projectId {
                    toast.error("Create a project before adding tasks");
                    busy = False;
                    return;
                }
                assignees: list[str] = [];
                for m in people {
                    if m.name == p.assignee {
                        assignees = [m.id];
                    }
                }
                made = await (
                    root spawn CreateTask(
                        title=p.title,
                        category=p.category,
                        priority=p.priority or "Medium",
                        status=p.status or "Backlog",
                        due_date=p.due_date,
                        notes=p.note,
                        assignee_ids=assignees,
                        project_id=projectId,
                    )
                );
                if not made.reports {
                    toast.error("Could not add that task");
                    busy = False;
                    return;
                }
            }
            setTurnState(index, "applied");
            clearProposal();
            announceRefresh();
            toast.success("Applied", {"description": p.title + where});
        } except Exception as e {
            toast.error("Could not apply that");
        }
        busy = False;
    }
    def setTurnState(index: int, state: str) {
        out: list[dict[str, any]] = [];
        at = 0;
        for t in turns {
            if at == index {
                out.append({**t, "state": state});
            } else {
                out.append(t);
            }
            at = at + 1;
        }
        turns = out;
    }
    def copyNote(index: int) {
        if index >= len(turns) {
            return;
        }
        note: any = turns[index]["note"];
        lines: list[str] = [note.headline, ""];
        lines = lines + noteSection("Shipped", note.shipped);
        lines = lines + noteSection("In flight", note.in_flight);
        lines = lines + noteSection("Blocked", note.blocked);
        lines = lines + noteSection("Needs attention", note.needs_attention);
        try {
            navigator.clipboard.writeText("\n".join(lines));
            toast.success("Standup note copied");
        } except Exception as e {
            toast.error("Could not reach the clipboard");
        }
    }
    def toggleMic {
        if listening {
            stopVoice();
            listening = False;
            return;
        }
        started = startVoice(lambda (text: str) { draft = text; }, lambda { listening = False; });
        listening = started;
        if not started {
            toast.error("Your browser would not start dictation");
        }
    }

    def focusComposer {
        if inputRef.current {
            inputRef.current.focus();
        }
    }
    async def runQuick(kind: str, value: str) {
        await quick(kind, value);
        if not narrow {
            focusComposer();
        }
    }
    def returnFocus {
        doc: any = document;
        trigger: any = doc.querySelector("[data-ask-trigger]");
        if doc.querySelector("[role=dialog][data-state=open]") {
            return;
        }
        if trigger and trigger.offsetParent {
            trigger.focus();
        }
    }

    def closePanel {
        if onOpenChange {
            launch(onOpenChange(False));
        }
        if docked {
            returnFocus();
        }
    }

    def openTask(e: any, id: str) {
        e.preventDefault();
        if not docked and onOpenChange {
            launch(onOpenChange(False));
        }
        if location.pathname == "/board" {
            w: any = window;
            w.dispatchEvent(new(w.CustomEvent, "flowline:open-task", {"detail": id}));
            return;
        }
        navigate("/board?task=" + id);
    }

    canListen = hasVoice();
    rows: list[dict[str, any]] = [];
    at = 0;
    for t in turns {
        rows.append({**t, "at": at});
        at = at + 1;
    }

    if docked and not open {
        return <span hidden={True} />;
    }
    titleClass = "truncate text-[13.5px] font-semibold";
    title: any = <h2 id="ask-title" className={titleClass}>
        Ask about this workspace
    </h2>;
    if not docked {
        title = <SheetTitle className={titleClass}>
            Ask about this workspace
        </SheetTitle>;
    }

    head = <div className="flex h-11 shrink-0 items-center gap-2 border-b pr-2 pl-3.5">
        <AiMark running={busy} />
        {title}
        <div className="ml-auto flex items-center gap-0.5">
            {
                if len(turns) > 0 {
                    <Button
                        key="clear"
                        variant="ghost"
                        size="sm"
                        className={"text-muted-foreground " + ("h-10 px-3" if narrow else "")}
                        onClick={lambda {
                            turns = [];
                            clearProposal();
                        }}
                    >
                    Clear
                </Button>
                }
            }
            <Button
                variant="ghost"
                size="icon-sm"
                className={"size-10" if narrow else ""}
                aria-label="Close Ask"
                title="Close (Esc)"
                onClick={closePanel}
            >
                <svg width={16} height={16} viewBox="0 0 16 16" aria-hidden="true">
                    <path
                        fill="none"
                        stroke="currentColor"
                        strokeWidth={1.6}
                        strokeLinecap="round"
                        d="m4 4 8 8M12 4l-8 8"
                    />
                </svg>
            </Button>
        </div>
    </div>;

    log = <div
        ref={logRef}
        className="min-h-0 flex-1 space-y-4 overflow-y-auto px-3.5 py-3.5 text-[13.5px] leading-relaxed"
        aria-live="polite"
        aria-busy={busy}
    >
        {
            if len(rows) == 0 {
                <div key="empty" className="space-y-3">
                    <div className="space-y-1 text-muted-foreground">
                        <p>Answers come from your board, projects, people and log.</p>
                        <p>A change comes back as a proposal you apply.</p>
                    </div>
                    <div className="divide-y border-y">
                        {
                            for q in QUICK_ASKS {
                                <button
                                    key={q["label"]}
                                    type="button"
                                    disabled={busy}
                                    onClick={lambda { runQuick(q["kind"], q["value"]) }}
                                    className="flex h-9 w-full items-center justify-between px-1 text-left text-[13.5px] text-foreground transition-colors hover:bg-accent disabled:opacity-50"
                                >
                                    {q["label"]}
                                    <svg
                                        width={14}
                                        height={14}
                                        viewBox="0 0 16 16"
                                        aria-hidden="true"
                                        className="text-subtle"
                                    >
                                        <path
                                            fill="none"
                                            stroke="currentColor"
                                            strokeWidth={1.6}
                                            strokeLinecap="round"
                                            strokeLinejoin="round"
                                            d="M3 8h9.5M9 4.5 12.5 8 9 11.5"
                                        />
                                    </svg>
                                </button>
                            }
                        }
                    </div>
                </div>
            }
        }
        {
            for r in rows {
                <div key={"turn" + str(r["at"])}>
                    {
                        if r["role"] == "user" {
                            <div
                                key="u"
                                className="ml-auto w-fit max-w-[90%] rounded-xl bg-muted px-2.5 py-1.5"
                            >{r["text"]}</div>
                        } elif r["kind"] == "note" {
                            <div key="note" className="rounded-md border bg-background p-3">
                                <div className="flex items-start gap-2">
                                    <p className="flex-1 font-medium leading-snug">
                                        {r["note"].headline}
                                    </p>
                                    <Button
                                        variant="ghost"
                                        size="sm"
                                        onClick={lambda { copyNote(r["at"]); }}
                                    >
                                Copy
                            </Button>
                                </div>
                                <div className="mt-3 space-y-3 border-t pt-3">
                                    <NoteList title="Shipped" items={r["note"].shipped} />
                                    <NoteList title="In flight" items={r["note"].in_flight} />
                                    <NoteList title="Blocked" items={r["note"].blocked} />
                                    <NoteList
                                        title="Needs attention"
                                        items={r["note"].needs_attention}
                                    />
                                </div>
                                <Citations cites={r["cites"] or []} onOpen={openTask} />
                            </div>
                        } elif r["kind"] == "proposal" {
                            <ProposalCard
                                key="prop"
                                proposal={r["proposal"]}
                                state={r["state"]}
                                busy={busy}
                                onApply={lambda { applyProposal(r["at"]) }}
                                onDismiss={lambda {
                                    setTurnState(r["at"], "dismissed");
                                    clearProposal();
                                }}
                            />
                        } elif r["kind"] == "error" {
                            <p key="err" className="flex items-start gap-2 text-muted-foreground">
                                <WarnIcon className="mt-1 shrink-0 text-warning" />
                                <span>{r["text"]}</span>
                            </p>
                        } else {
                            <div key="text">
                                <Markdown text={r["text"]} />
                                <Citations cites={r["cites"] or []} onOpen={openTask} />
                            </div>
                        }
                    }
                </div>
            }
        }
        {
            if busy {
                <p key="busy" className="flex items-center gap-2 text-muted-foreground"><AiMark
                        running={True}
                    />
                Reading your workspace
            </p>
            }
        }
    </div>;

    foot = <div
        className="shrink-0 space-y-2 border-t px-3.5 pt-2.5 pb-[max(0.75rem,env(safe-area-inset-bottom))]"
    >
        {
            if len(rows) > 0 {
                <div
                    key="again"
                    className="flex flex-wrap items-center gap-x-3 gap-y-1 text-xs text-muted-foreground"
                >
                    {
                        for q in QUICK_ASKS {
                            <button
                                key={q["label"]}
                                type="button"
                                disabled={busy}
                                onClick={lambda { runQuick(q["kind"], q["value"]) }}
                                className="rounded-sm hover:text-foreground hover:underline disabled:opacity-50"
                            >{q["label"]}</button>
                        }
                    }
                </div>
            }
        }
        <div className="flex items-center gap-1.5">
            <input
                ref={inputRef}
                value={draft}
                placeholder="Ask, or describe a change"
                aria-label="Ask, or describe a change"
                readOnly={busy}
                onChange={lambda (e: any) { draft = e.target.value; }}
                onKeyDown={lambda (e: any) {
                    if e.key == "Enter" {
                        launch(send());
                    }
                }}
                className="h-9 min-w-0 flex-1 rounded-md border border-input bg-card px-2.5 text-[13.5px] placeholder:text-subtle focus-visible:outline-offset-[-1px] read-only:opacity-60"
            />
            {
                if canListen {
                    <Button
                        key="mic"
                        variant={"secondary" if listening else "outline"}
                        size="icon"
                        className="size-9"
                        aria-label={"Stop dictating" if listening else "Dictate"}
                        title={"Stop dictating" if listening else "Dictate"}
                        aria-pressed={listening}
                        onClick={toggleMic}
                    >
                        <svg width={16} height={16} viewBox="0 0 16 16" aria-hidden="true">
                            <path
                                fill="none"
                                stroke="currentColor"
                                strokeWidth={1.5}
                                strokeLinecap="round"
                                d="M8 10.5a2.5 2.5 0 0 0 2.5-2.5V4a2.5 2.5 0 0 0-5 0v4A2.5 2.5 0 0 0 8 10.5zM12.5 7.5a4.5 4.5 0 0 1-9 0M8 12v2"
                            />
                        </svg>
                    </Button>
                }
            }
            <Button
                variant="outline"
                size="icon"
                className="size-9"
                aria-label="Send"
                title="Send"
                disabled={busy or not draft.strip()}
                onClick={send}
            >
                <svg width={16} height={16} viewBox="0 0 16 16" aria-hidden="true">
                    <path
                        fill="none"
                        stroke="currentColor"
                        strokeWidth={1.6}
                        strokeLinecap="round"
                        strokeLinejoin="round"
                        d="M3 8h9.5M9 4.5 12.5 8 9 11.5"
                    />
                </svg>
            </Button>
        </div>
        <p className="text-xs text-muted-foreground">
            Answers come from your workspace only. Nothing changes until you press Apply.
        </p>
    </div>;

    if docked {
        return <aside
            ref={panelRef}
            data-ask-panel="docked"
            aria-labelledby="ask-title"
            className="sticky top-12 z-30 flex h-[calc(100dvh-3rem)] w-[360px] shrink-0 flex-col self-start border-l bg-card"
        >{head}{log}{foot}</aside>;
    }

    return <Sheet
        open={open}
        onOpenChange={lambda (o: bool) {
            if onOpenChange {
                launch(onOpenChange(o));
            }
        }}
    >
        <SheetContent
            data-ask-panel="sheet"
            side={"bottom" if narrow else "right"}
            aria-describedby={None}
            onOpenAutoFocus={lambda (e: any) {
                e.preventDefault();
                focusComposer();
            }}
            onCloseAutoFocus={lambda (e: any) {
                e.preventDefault();
                returnFocus();
            }}
            className="gap-0 p-0 [&>[data-slot=sheet-close]]:hidden data-[side=bottom]:h-[88dvh] data-[side=bottom]:rounded-t-xl data-[side=right]:w-[400px] data-[side=right]:sm:max-w-[400px]"
        >{head}{log}{foot}</SheetContent>
    </Sheet>;
}

impl Citations(cites: list[dict[str, str]], onOpen: Callable[[any, str], any]) -> JsxElement {
    if len(cites) == 0 {
        return <span hidden={True} />;
    }
    return <div className="mt-2.5 grid gap-1 border-t pt-2 text-[12.5px]">
        <span className="text-muted-foreground">Tasks in this answer</span>
        {
            for c in cites {
                <a
                    key={c["id"]}
                    href={"/board?task=" + c["id"]}
                    onClick={lambda (e: any) { onOpen(e, c["id"]) }}
                    className="w-fit max-w-full truncate text-foreground underline decoration-input underline-offset-2 hover:decoration-foreground"
                >{c["title"]}</a>
            }
        }
    </div>;
}

impl NoteList(title: str, items: list[str]) -> JsxElement {
    if not items or len(items) == 0 {
        return <span hidden={True} />;
    }
    return <div>
        <div className="text-xs font-medium text-muted-foreground">{title}</div>
        <ul className="mt-1 space-y-1">
            {
                for it in items {
                    <li key={it} className="flex gap-2 leading-snug">
                        <span className="mt-2 h-1 w-1 shrink-0 rounded-full bg-muted-foreground" />
                        <span>{it}</span>
                    </li>
                }
            }
        </ul>
    </div>;
}

impl ProposalCard(
    proposal: any, state: str, busy: bool, onApply: Callable[[], any], onDismiss: Callable[[], any]
) -> JsxElement {
    moving = proposal.kind == "move_task";
    usable = proposal.kind in ["create_task", "move_task"];

    facts: list[dict[str, str]] = [];
    if proposal.project {
        facts.append({"k": "Project", "v": proposal.project});
    }
    if proposal.assignee {
        facts.append({"k": "Assignee", "v": proposal.assignee});
    }
    if proposal.status {
        facts.append({"k": "Column", "v": proposal.status});
    }
    if proposal.priority {
        facts.append({"k": "Priority", "v": proposal.priority});
    }
    if proposal.category {
        facts.append({"k": "Category", "v": proposal.category});
    }
    if proposal.due_date {
        facts.append({"k": "Due", "v": prettyDay(proposal.due_date)});
    }

    return <div
        data-proposal-card={state or "pending"}
        className={"rounded-xl border bg-card p-3" if state == "applied" or not usable else ("ai-card" if not state else "rounded-xl border p-3 opacity-70")}
    >
        <div className="flex items-center gap-2 text-xs text-muted-foreground">
            <AiMark />
            <span className="font-semibold text-foreground">
                {("Task added" if not moving else "Task moved")
                    if state == "applied"
                    else ("Proposed move" if moving else "Proposed task")}
            </span>
            {
                if proposal.confidence and proposal.confidence != "high" {
                    <span key="conf">{" · " + proposal.confidence + " confidence"}</span>
                }
            }
        </div>
        {
            if usable {
                <p key="title" className="mt-1.5 font-medium leading-snug">{proposal.title}</p>
            }
        }
        {
            if len(facts) > 0 {
                <dl key="facts" className="mt-2 grid grid-cols-[auto_1fr] gap-x-3 gap-y-1">
                    {
                        for f in facts {
                            <div key={f["k"]} className="contents">
                                <dt className="text-xs text-muted-foreground">{f["k"]}</dt>
                                <dd className="text-xs font-medium">{f["v"]}</dd>
                            </div>
                        }
                    }
                </dl>
            }
        }
        {
            if proposal.note {
                <p key="note" className="mt-2 text-xs leading-snug text-muted-foreground">
                    {proposal.note}
                </p>
            }
        }
        {
            if not usable {
                <p key="nope" className="mt-2 text-muted-foreground">
                    That does not look like a board change. Switch to Ask to get an answer instead.
                </p>
            } elif state == "applied" {
                <p
                    key="done"
                    className="mt-3 flex items-center gap-1.5 text-xs font-semibold text-success"
                ><svg
                        width={14}
                        height={14}
                        viewBox="0 0 16 16"
                        fill="none"
                        stroke="currentColor"
                        strokeWidth={1.8}
                        strokeLinecap="round"
                        strokeLinejoin="round"
                        aria-hidden="true"
                    ><path d="m3.5 8.5 3 3 6-7" /></svg>
                    Applied to the board.
                </p>
            } elif state == "dismissed" {
                <p key="gone" className="mt-3 text-xs text-muted-foreground">
                    Dismissed.
                </p>
            } else {
                <div key="acts" className="mt-3 flex gap-2">
                    <Button size="sm" disabled={busy} onClick={onApply}>Apply</Button>
                    <Button size="sm" variant="ghost" disabled={busy} onClick={onDismiss}>
                        Dismiss
                    </Button>
                </div>
            }
        }
    </div>;
}
