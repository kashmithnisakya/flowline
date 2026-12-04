impl shortStamp(iso: str) -> str {
    if not iso {
        return "";
    }
    return iso[:16].replace("T", " ");
}

impl minutesSince(iso: str) -> float {
    if not iso {
        return -1.0;
    }
    then = new(Date, iso);
    now = new(Date);
    ms: float = (now.getTime() - then.getTime()) as float;
    if ms < 0.0 {
        ms = 0.0;
    }
    return ms / 60000.0;
}

impl timeAgo(iso: str) -> str {
    if not iso {
        return "";
    }
    mins = int(minutesSince(iso));
    if mins < 1 {
        return "just now";
    }
    if mins < 60 {
        return str(mins) + "m ago";
    }
    hours = int(mins / 60);
    if hours < 24 {
        return str(hours) + "h ago";
    }
    days = int(hours / 24);
    if days < 31 {
        return str(days) + "d ago";
    }
    return iso[:10];
}

impl GithubSection(
    openNonce: int = 0, syncKey: int = 0, onChanged: Callable[[], any] = None
) -> JsxElement {
    has conn: GithubConnectionView | None = None,
        configGaps: list[str] = [],
        loading: bool = True,
        starting: bool = False,
        confirmDisconnect: bool = False,
        disconnecting: bool = False,
        syncing: bool = False,
        repos: list[RepoView] = [],
        projects: list[Project] = [],
        repoId: str = "",
        listOpen: bool = False,
        tab: str = "issues",
        searchQuery: str = "",
        searchDraft: str = "",
        pickerOpen: bool = False,
        pickerQuery: str = "",
        pickerRows: list[GhRepoRow] = [],
        pickerLoading: bool = False,
        pickerPage: int = 1,
        pickerRef: Ref[any] = Ref(),
        pickerMore: bool = False,
        pickerLoadingMore: bool = False,
        pickerProject: str = "",
        attaching: str = "",
        issues: list[GhIssueRow] = [],
        issueState: str = "open",
        issuePage: int = 1,
        issueHasMore: bool = False,
        issueLoading: bool = False,
        issueMore: bool = False,
        issueSyncedAt: str = "",
        prSyncedAt: str = "",
        refreshing: bool = False,
        selected: list[int] = [],
        importProject: str = "none",
        importStatus: str = "Backlog",
        steps: list[StepView] = [],
        importStep: str = "",
        importing: bool = False,
        pulls: list[GhPrRow] = [],
        prState: str = "open",
        prPage: int = 1,
        prHasMore: bool = False,
        prLoading: bool = False,
        prMore: bool = False,
        handled: Ref[any] = Ref(),
        followed: Ref[any] = Ref();

    async can with entry {
        await boot();
    }
    async can with (repoId, listOpen, tab, issueState, prState, searchQuery) entry {
        if repoId and listOpen {
            if tab == "issues" {
                await loadIssues(True, False);
            } else {
                await loadPulls(True, False);
            }
        }
    }
    can with (repoId, listOpen, tab, searchQuery) entry {
        w: any = window;
        if repoId and listOpen {
            qs = "?tab=github&repo=" + repoId + "&view=" + tab;
            if searchQuery {
                qs = qs + "&q=" + encodeURIComponent(searchQuery);
            }
            blank: dict[str, any] = {};
            w.history.replaceState(blank, "", "/workspace" + qs);
        }
    }

    async def boot {
        w: any = window;
        params: any = new(w.URLSearchParams, w.location.search);
        installation = params.get("installation_id") or "";
        state = params.get("state") or "";
        code = params.get("code") or "";
        wantRepo = params.get("repo") or "";
        wantTab = params.get("view") or "";
        wantQuery = params.get("q") or "";
        if wantRepo {
            repoId = wantRepo;
        }
        if wantTab in ["issues", "pulls"] {
            tab = wantTab;
        }
        if wantRepo or wantTab {
            listOpen = True;
        }
        if wantQuery {
            searchQuery = wantQuery;
            searchDraft = wantQuery;
        }
        if installation and state and not INSTALL_ONCE["pending"] {
            blank: dict[str, any] = {};
            window.history.replaceState(blank, "", "/workspace?tab=github");
            installId = 0;
            try {
                installId = int(installation);
            } except Exception as e {
                installId = 0;
            }
            INSTALL_ONCE["pending"] = promised(finishInstall(code, installId, state));
        }
        if INSTALL_ONCE["pending"] {
            await INSTALL_ONCE["pending"];
        }
        await loadShared(wantRepo);
        loading = False;
    }
    async def finishInstall(code: str, installId: int, state: str) {
        blank: dict[str, any] = {};
        try {
            result = await (
                root spawn CompleteGithubInstall(code=code, installation_id=installId, state=state)
            );
            payload = result.reports[0] if result.reports else blank;
            if payload["ok"] {
                forgetWorkspace();
                toast.success("GitHub connected");
            } else {
                toast.error(payload["message"] or "That install could not be finished.");
            }
        } except Exception as e {
            toast.error("Could not finish the GitHub install");
        }
    }
    async def loadStatus {
        try {
            result = await (root spawn GithubStatus());
            view = result.reports[0] if result.reports else None;
            if view {
                conn = view;
                gaps: list[str] = view.missing_config;
                configGaps = gaps;
                try {
                    localStorage.setItem(GITHUB_KEY, "1" if view.connected else "0");
                } except Exception as e {
                    configGaps = gaps;
                }
            }
        } except Exception as e {
            toast.error("Could not read the GitHub connection");
        }
    }
    async def loadShared(wantRepo: str = "") {
        ws = await loadWorkspace();
        if not ws["ok"] {
            toast.error("Could not load this workspace's GitHub connection and repositories");
            return;
        }
        view: any = ws["github"];
        if view {
            conn = view;
            gaps: list[str] = view.missing_config;
            configGaps = gaps;
            try {
                localStorage.setItem(GITHUB_KEY, "1" if view.connected else "0");
            } except Exception as e {
                configGaps = gaps;
            }
        }
        adoptLists(ws, wantRepo);
    }
    def adoptLists(ws: dict[str, any], wantRepo: str = "") {
        try {
            fetched: list[RepoView] = ws["repos"];
            repos = fetched;
            fetchedProjects: list[Project] = ws["projects"];
            projects = fetchedProjects;
            actives: list[Project] = [p for p in fetchedProjects if p.active];
            if not pickerProject and len(actives) == 1 {
                pickerProject = jid(actives[0]);
            }
            stepRows: list[StepView] = ws["steps"];
            steps = stepRows;
            if not importStep and len(stepRows) > 0 {
                landing = stepRows[0].id;
                for s in stepRows {
                    if s.kind == "start" {
                        landing = s.id;
                        break;
                    }
                }
                importStep = landing;
            }
            kept = wantRepo or repoId;
            if kept and len([r for r in fetched if r.id == kept]) == 0 {
                kept = "";
            }
            if not kept and len(fetched) > 0 {
                kept = fetched[0].id;
            }
            if kept != repoId {
                repoId = kept;
            }
        } except Exception as e {
            toast.error("Could not load this workspace's repositories");
        }
    }
    async def followPage {
        if loading {
            return;
        }
        ws = await loadWorkspace();
        if ws["ok"] {
            adoptLists(ws);
        }
    }
    async def tellPage {
        if onChanged {
            await onChanged();
        }
    }
    async def startInstall {
        if starting {
            return;
        }
        starting = True;
        blank: dict[str, any] = {};
        try {
            result = await (root spawn StartGithubInstall());
            payload = result.reports[0] if result.reports else blank;
            if payload["ok"] and payload["url"] {
                window.location.href = payload["url"];
                return;
            }
            gaps = payload["missing"] or [];
            configGaps = gaps;
            if not gaps {
                toast.error(payload["message"] or "Could not start the GitHub install");
            }
        } except Exception as e {
            toast.error("Could not start the GitHub install");
        }
        starting = False;
    }
    async def disconnect {
        if disconnecting {
            return;
        }
        disconnecting = True;
        try {
            await (root spawn DisconnectGithub());
            forgetWorkspace();
            confirmDisconnect = False;
            repoId = "";
            listOpen = False;
            issues = [];
            pulls = [];
            selected = [];
            pickerRows = [];
            await loadStatus();
            toast.success("Disconnected from GitHub");
            await tellPage();
        } except Exception as e {
            toast.error("Could not disconnect from GitHub");
        }
        disconnecting = False;
    }
    async def syncNow {
        await runSync(False);
    }
    async def resyncAll {
        await runSync(True);
    }
    async def runSync(full: bool) {
        if syncing {
            return;
        }
        syncing = True;
        linked = 0;
        added = 0;
        moved = 0;
        failure = "";
        try {
            rounds = 0;
            more = True;
            while more and rounds < SYNC_ROUNDS {
                rounds = rounds + 1;
                result = await (root spawn SyncGithub(full=(full and rounds == 1)));
                forgetWorkspace();
                payload = result.reports[0] if result.reports else None;
                if not payload or not payload["ok"] {
                    failure = str(payload["message"]) if payload else "Sync failed";
                    break;
                }
                linked = int(payload["linked"] or 0);
                added = added + int(payload["auto_added"] or 0);
                moved = moved + int(payload["auto_done"] or 0);
                failure = str(payload["failure"] or "");
                more = bool(payload["has_more"]) and not failure;
            }
            await loadStatus();
            rResult = await (root spawn ListRepos());
            repos = rResult.reports[0] if rResult.reports else repos;
            if listOpen and tab == "issues" {
                await loadIssues(True, False);
            } elif listOpen {
                await loadPulls(True, False);
            }
            if failure {
                toast.error(failure);
            } else {
                msg: str = "Synced " + str(linked) + " tasks";
                if added > 0 {
                    msg = msg + " · " + str(added) + " issues added";
                }
                if moved > 0 {
                    msg = msg + " · " + str(moved) + " moved to Done";
                }
                toast.success(msg);
            }
            w: any = window;
            w.dispatchEvent(new(w.CustomEvent, "flowline:refresh"));
            await tellPage();
        } except Exception as e {
            toast.error("Could not sync with GitHub");
        }
        syncing = False;
    }
    async def openPicker {
        pickerOpen = True;
        await searchRepos();
    }
    async def searchRepos {
        pickerLoading = True;
        blank: dict[str, any] = {};
        try {
            needle = pickerQuery.strip();
            pickerRef.current = needle;
            result = await (root spawn ListGithubRepos(query=needle, page=1));
            payload = result.reports[0] if result.reports else blank;
            if payload["ok"] {
                pickerRows = payload["rows"] or [];
                pickerPage = 1;
                pickerMore = bool(payload["has_more"]);
            } else {
                pickerRows = [];
                pickerMore = False;
                toast.error(payload["message"] or "GitHub would not list your repositories");
            }
        } except Exception as e {
            toast.error("Could not reach GitHub");
        }
        pickerLoading = False;
    }
    async def moreRepos {
        if pickerLoadingMore {
            return;
        }
        wanted = pickerPage + 1;
        needle = pickerQuery.strip();
        have = [r for r in pickerRows];
        pickerLoadingMore = True;
        blank: dict[str, any] = {};
        try {
            result = await (root spawn ListGithubRepos(query=needle, page=wanted));
            payload = result.reports[0] if result.reports else blank;
            if payload["ok"] and pickerRef.current == needle {
                merged = have + (payload["rows"] or []);
                merged.sort(key=lambda (r: GhRepoRow) { r.full_name });
                pickerRows = merged;
                pickerPage = wanted;
                pickerMore = bool(payload["has_more"]);
            } else {
                toast.error(payload["message"] or "GitHub would not list your repositories");
            }
        } except Exception as e {
            toast.error("Could not reach GitHub");
        }
        pickerLoadingMore = False;
    }
    async def attachRepo(fullName: str) {
        if attaching {
            return;
        }
        project = pickerProject;
        if not project {
            toast.error("Pick the project its issues land in first");
            return;
        }
        attaching = fullName;
        try {
            result = await (root spawn AddRepo(full_name=fullName, project_id=project));
            added = result.reports[0] if result.reports else None;
            forgetWorkspace();
            await loadShared();
            await searchRepos();
            if added {
                selectRepo(added.id);
            }
            toast.success("Added " + fullName);
            await tellPage();
        } except Exception as e {
            toast.error("Could not add " + fullName);
        }
        attaching = "";
    }
    async def toggleAutoSync(rid: str, enabled: bool) {
        try {
            result = await (root spawn SetRepoAutoSync(repo_id=rid, enabled=enabled));
            payload = result.reports[0] if result.reports else None;
            if payload and payload["ok"] {
                forgetWorkspace();
                rResult = await (root spawn ListRepos());
                repos = rResult.reports[0] if rResult.reports else [];
                toast.success(
                    "Importing issues on. This repository's existing issues arrive on the next "
                    "sync."
                        if enabled
                        else "Importing issues turned off",
                );
                await tellPage();
            } else {
                toast.error("Could not update that repository");
            }
        } except Exception as e {
            toast.error("Could not update that repository");
        }
    }
    async def toggleAutoDone(rid: str, enabled: bool) {
        try {
            result = await (root spawn SetRepoAutoDone(repo_id=rid, enabled=enabled));
            payload = result.reports[0] if result.reports else None;
            if payload and payload["ok"] {
                forgetWorkspace();
                rResult = await (root spawn ListRepos());
                repos = rResult.reports[0] if rResult.reports else [];
                toast.success(
                    "Merged pull requests and closed issues will move their cards to Done"
                        if enabled
                        else "Moving cards to Done turned off",
                );
                await tellPage();
            } else {
                toast.error("Could not update that repository");
            }
        } except Exception as e {
            toast.error("Could not update that repository");
        }
    }
    async def toggleAutoClose(rid: str, enabled: bool) {
        try {
            result = await (root spawn SetRepoAutoClose(repo_id=rid, enabled=enabled));
            payload = result.reports[0] if result.reports else None;
            if payload and payload["ok"] {
                forgetWorkspace();
                rResult = await (root spawn ListRepos());
                repos = rResult.reports[0] if rResult.reports else [];
                toast.success(
                    "Cards reaching Done will close their GitHub issue, and reopen it when moved "
                    "back"
                        if enabled
                        else "Closing issues from Flowline turned off",
                );
                await tellPage();
            } else {
                toast.error("Could not update that repository");
            }
        } except Exception as e {
            toast.error("Could not update that repository");
        }
    }
    async def toggleLabelSync(rid: str, enabled: bool) {
        try {
            result = await (root spawn SetRepoLabelSync(repo_id=rid, enabled=enabled));
            payload = result.reports[0] if result.reports else None;
            if payload and payload["ok"] {
                forgetWorkspace();
                rResult = await (root spawn ListRepos());
                repos = rResult.reports[0] if rResult.reports else [];
                made = int(payload["labels"] or 0);
                toast.success(
                    (
                        "Moves will add the flow line's labels on GitHub"
                        + (" · created " + str(made) + " labels" if made > 0 else "")
                    )
                        if enabled
                        else "Writing labels to GitHub turned off",
                );
                await tellPage();
            } else {
                toast.error("Could not update that repository");
            }
        } except Exception as e {
            toast.error("Could not update that repository");
        }
    }
    async def loadIssues(reset: bool, refresh: bool) {
        if not repoId {
            return;
        }
        wanted = 1;
        if reset {
            issueLoading = True;
        } else {
            issueMore = True;
            wanted = issuePage + 1;
        }
        base: list[GhIssueRow] = issues;
        if reset {
            base = [];
        }
        q = searchQuery.strip();
        blank: dict[str, any] = {};
        try {
            result = (
                await (
                    root spawn SearchRepoItems(
                        repo_id=repoId, kind="issues", query=q, state=issueState, page=wanted
                    )
                )
            )
                if q
                else (
                    await (
                        root spawn ListRepoIssues(
                            repo_id=repoId, state=issueState, page=wanted, refresh=refresh
                        )
                    )
                );
            payload = result.reports[0] if result.reports else blank;
            if payload["ok"] {
                if reset and not q and not refresh and not payload["synced_at"] {
                    await loadIssues(True, True);
                    return;
                }
                issues = base + (payload["rows"] or []);
                issuePage = payload["page"] or wanted;
                issueHasMore = bool(payload["has_more"]);
                if not q {
                    issueSyncedAt = str(payload["synced_at"] or "");
                }
                if reset {
                    selected = [];
                }
            } else {
                toast.error(payload["message"] or "GitHub would not list those issues");
            }
        } except Exception as e {
            toast.error("Could not load issues");
        }
        issueLoading = False;
        issueMore = False;
    }
    async def loadPulls(reset: bool, refresh: bool) {
        if not repoId {
            return;
        }
        wanted = 1;
        if reset {
            prLoading = True;
        } else {
            prMore = True;
            wanted = prPage + 1;
        }
        base: list[GhPrRow] = pulls;
        if reset {
            base = [];
        }
        q = searchQuery.strip();
        blank: dict[str, any] = {};
        try {
            result = (
                await (
                    root spawn SearchRepoItems(
                        repo_id=repoId, kind="pulls", query=q, state=prState, page=wanted
                    )
                )
            )
                if q
                else (
                    await (
                        root spawn ListRepoPulls(
                            repo_id=repoId, state=prState, page=wanted, refresh=refresh
                        )
                    )
                );
            payload = result.reports[0] if result.reports else blank;
            if payload["ok"] {
                if reset and not q and not refresh and not payload["synced_at"] {
                    await loadPulls(True, True);
                    return;
                }
                pulls = base + (payload["rows"] or []);
                prPage = payload["page"] or wanted;
                prHasMore = bool(payload["has_more"]);
                if not q {
                    prSyncedAt = str(payload["synced_at"] or "");
                }
            } else {
                toast.error(payload["message"] or "GitHub would not list those pull requests");
            }
        } except Exception as e {
            toast.error("Could not load pull requests");
        }
        prLoading = False;
        prMore = False;
    }
    async def refreshList {
        if refreshing {
            return;
        }
        refreshing = True;
        try {
            if tab == "issues" {
                await loadIssues(True, True);
            } else {
                await loadPulls(True, True);
            }
        } except Exception as e {
            toast.error("Could not read GitHub");
        }
        refreshing = False;
    }
    async def importSelected {
        if importing or not selected {
            return;
        }
        importing = True;
        blank: dict[str, any] = {};
        try {
            project = importProject if importProject != "none" else "";
            result = await (
                root spawn ImportIssues(
                    repo_id=repoId,
                    numbers=selected,
                    project_id=project,
                    status=importStatus,
                    step_id=importStep,
                )
            );
            payload = result.reports[0] if result.reports else blank;
            if payload["ok"] {
                made = len(payload["imported"] or []);
                skipped = len(payload["skipped"] or []);
                failed = len(payload["failed"] or []);
                note = str(made) + " imported";
                if skipped {
                    note = note + ", " + str(skipped) + " already on the board";
                }
                if failed {
                    note = note + ", " + str(failed) + " GitHub would not return";
                }
                toast.success(note);
                selected = [];
                await loadIssues(True, False);
                w: any = window;
                w.dispatchEvent(new(w.CustomEvent, "flowline:refresh"));
                forgetWorkspace();
                await tellPage();
            } else {
                toast.error(payload["message"] or "Could not import those issues");
            }
        } except Exception as e {
            toast.error("Could not import those issues");
        }
        importing = False;
    }
    def toggleIssue(number: int) {
        if number in selected {
            selected = [n for n in selected if n != number];
        } else {
            selected = selected + [number];
        }
    }
    def selectRepo(value: str) {
        repoId = value;
        issues = [];
        pulls = [];
        selected = [];
        issuePage = 1;
        prPage = 1;
        importProject = "none";
    }
    def openList(value: str) {
        if value != repoId {
            selectRepo(value);
        }
        listOpen = True;
    }
    def closeList {
        listOpen = False;
        blank: dict[str, any] = {};
        window.history.replaceState(blank, "", "/workspace?tab=github");
    }
    def runSearch {
        searchQuery = searchDraft.strip();
    }
    def clearSearch {
        searchDraft = "";
        searchQuery = "";
    }
    if not handled.current {
        handled.current = openNonce + 1;
    }

    useEffect(
        lambda {
            if openNonce + 1 != handled.current {
                handled.current = openNonce + 1;
                launch(openPicker());
            }
        },
        [openNonce],
    );

    if not followed.current {
        followed.current = syncKey + 1;
    }

    useEffect(
        lambda {
            if syncKey + 1 != followed.current {
                followed.current = syncKey + 1;
                launch(followPage());
            }
        },
        [syncKey],
    );
    connected = False;
    invalid = False;
    login = "";
    avatar = "";
    connectedAgo = "";
    lastSyncAgo = "";
    lastEventAgo = "";
    liveNow = False;
    exactStamps = "";
    if conn {
        connected = conn.connected;
        invalid = conn.status == "invalid";
        login = conn.account_login;
        avatar = conn.account_avatar;
        connectedAgo = timeAgo(conn.connected_at);
        lastSyncAgo = timeAgo(conn.last_sync_at);
        lastEventAgo = timeAgo(conn.webhook_seen_at);
        liveNow = bool(conn.webhook_seen_at)
            and minutesSince(conn.webhook_seen_at) < LIVE_WINDOW_MINUTES;
        exactStamps = shortStamp(conn.connected_at);
        if conn.last_sync_at {
            exactStamps = exactStamps + " · last sync " + shortStamp(conn.last_sync_at);
        }
        if conn.webhook_seen_at {
            exactStamps = exactStamps + " · last event " + shortStamp(conn.webhook_seen_at);
        }
    }
    syncLine = "The server syncs every five minutes";
    if lastEventAgo and not liveNow {
        syncLine = "Last GitHub event " + lastEventAgo;
    }
    syncLine = syncLine + ((" · synced " + lastSyncAgo) if lastSyncAgo else " · not synced yet");
    if connectedAgo {
        exactStamps = "Connected " + connectedAgo + " (" + exactStamps + ")";
    }
    repoProjectName: str = "";
    repoName = "";
    for rp in repos {
        if rp.id == repoId {
            repoProjectName = rp.project_name;
            repoName = rp.full_name;
        }
    }
    shownCount = len(issues) if tab == "issues" else len(pulls);
    moreLeft = issueHasMore if tab == "issues" else prHasMore;
    countNum = str(shownCount) + ("+" if moreLeft else "");
    countWord = " issues" if tab == "issues" else " pull requests";
    if shownCount == 1 and not moreLeft {
        countWord = " issue" if tab == "issues" else " pull request";
    }
    listSyncedAt = issueSyncedAt if tab == "issues" else prSyncedAt;
    listAge = ("read " + timeAgo(listSyncedAt)) if listSyncedAt else "not read yet";
    return <SectionPanel
        section="github"
        title="GitHub"
        note={<GithubConnNote avatar={avatar} login={login} liveNow={liveNow} lastEventAgo={lastEventAgo} syncLine={syncLine} stamps={exactStamps} /> if connected and not loading else None}
        actions={<GithubConnActions syncing={syncing} onSync={syncNow} onResync={resyncAll} onDisconnect={lambda { confirmDisconnect = True; }} /> if connected and not loading else None}
    >
        {
            if invalid {
                <div key="banner" className="px-4 pt-4">
                    <ReconnectBanner busy={starting} onReconnect={startInstall} />
                </div>
            }
        }
        <Reveal ready={not loading} frame={<GithubFrame />}>
            {
                if not connected {
                    <div key="connect" className={FLUSH}>
                        <ConnectCard
                            starting={starting}
                            missing={configGaps}
                            onInstall={startInstall}
                        />
                    </div>
                } elif not listOpen {
                    <div key="table">
                        {
                            if len(repos) == 0 {
                                <GithubNoRepo key="none" onAdd={openPicker} />
                            } else {
                                <GithubRepoTable
                                    key="rows"
                                    repos={repos}
                                    onOpen={openList}
                                    onAdd={openPicker}
                                    onSync={toggleAutoSync}
                                    onDone={toggleAutoDone}
                                    onClose={toggleAutoClose}
                                    onLabels={toggleLabelSync}
                                />
                            }
                        }
                    </div>
                } else {
                    <div key="work" className="flex flex-col gap-3 p-4">
                        <div>
                            <Button
                                variant="ghost"
                                size="sm"
                                className="-ml-2 text-muted-foreground"
                                onClick={closeList}
                            ><Chevron facing="left" />
                                All repositories
                            </Button>
                        </div>
                        <div className="grid items-start gap-5 lg:grid-cols-[220px_minmax(0,1fr)]">
                            <RepoRail
                                repos={repos}
                                selected={repoId}
                                onSelect={selectRepo}
                                onAdd={openPicker}
                            />
                            <div className="flex min-w-0 flex-col gap-4">
                                {
                                    if not repoId {
                                        <div key="norepo" className="surface">
                                            <GithubNoRepo onAdd={openPicker} />
                                        </div>
                                    } else {
                                        <div key="repo" className="flex min-w-0 flex-col gap-4">
                                            <div
                                                className="flex flex-wrap items-center gap-x-3 gap-y-2"
                                            >
                                                <IconGithub size={18} className="shrink-0" />
                                                <h3
                                                    className="num min-w-0 truncate text-base font-semibold"
                                                >{repoName}</h3>
                                                <span
                                                    className="text-[12.5px] text-muted-foreground"
                                                >
                                                    {("Issues land in " + repoProjectName)
                                                        if repoProjectName
                                                        else "No project picked for its issues"}
                                                </span>
                                            </div>
                                            {
                                                for r in [x for x in repos if x.id == repoId] {
                                                    <RepoAutomation
                                                        key={r.id}
                                                        repo={r}
                                                        onSync={lambda (v: bool) { toggleAutoSync(r.id, v) }}
                                                        onDone={lambda (v: bool) { toggleAutoDone(r.id, v) }}
                                                        onClose={lambda (v: bool) { toggleAutoClose(r.id, v) }}
                                                        onLabels={lambda (v: bool) { toggleLabelSync(r.id, v) }}
                                                    />
                                                }
                                            }
                                            <div className="surface">
                                                <GithubListBar
                                                    tab={tab}
                                                    state={issueState if tab == "issues" else prState}
                                                    countNum={countNum}
                                                    countWord={countWord}
                                                    listAge={listAge}
                                                    showAge={not searchQuery}
                                                    refreshing={refreshing}
                                                    refreshBusy={refreshing or issueLoading or prLoading}
                                                    onTab={lambda (v: str) { tab = v; }}
                                                    onState={lambda (v: str) {
                                                        if tab == "issues" {
                                                            issueState = v;
                                                        } else {
                                                            prState = v;
                                                        }
                                                    }}
                                                    onRefresh={refreshList}
                                                >
                                                    <GithubSearchBox
                                                        label={"Search issues" if tab == "issues" else "Search pull requests"}
                                                        draft={searchDraft}
                                                        committed={searchQuery}
                                                        onDraft={lambda (v: str) { searchDraft = v; }}
                                                        onRun={runSearch}
                                                        onClear={clearSearch}
                                                    />
                                                </GithubListBar>
                                                {
                                                    if tab == "issues" {
                                                        <IssueImportTable
                                                            key="issues"
                                                            rows={issues}
                                                            loading={issueLoading}
                                                            loadingMore={issueMore}
                                                            hasMore={issueHasMore}
                                                            state={issueState}
                                                            selected={selected}
                                                            projectName={repoProjectName}
                                                            projects={[p for p in projects if p.active]}
                                                            projectId={importProject}
                                                            status={importStatus}
                                                            steps={steps}
                                                            stepId={importStep}
                                                            query={searchQuery}
                                                            importing={importing}
                                                            onState={lambda (v: str) { issueState = v; }}
                                                            onToggle={toggleIssue}
                                                            onProject={lambda (v: str) { importProject = v; }}
                                                            onStatus={lambda (v: str) { importStatus = v; }}
                                                            onStep={lambda (v: str) { importStep = v; }}
                                                            onImport={importSelected}
                                                            onLoadMore={lambda { loadIssues(False, False) }}
                                                            onClear={lambda { selected = []; }}
                                                        />
                                                    } else {
                                                        <PrTable
                                                            key="pulls"
                                                            rows={pulls}
                                                            loading={prLoading}
                                                            loadingMore={prMore}
                                                            hasMore={prHasMore}
                                                            state={prState}
                                                            query={searchQuery}
                                                            onState={lambda (v: str) { prState = v; }}
                                                            onLoadMore={lambda { loadPulls(False, False) }}
                                                        />
                                                    }
                                                }
                                            </div>
                                        </div>
                                    }
                                }
                            </div>
                        </div>
                    </div>
                }
            }
        </Reveal>
        <RepoPicker
            open={pickerOpen}
            query={pickerQuery}
            rows={pickerRows}
            loading={pickerLoading}
            projects={[p for p in projects if p.active]}
            projectId={pickerProject}
            attaching={attaching}
            onQuery={lambda (v: str) { pickerQuery = v; }}
            onSearch={searchRepos}
            onProject={lambda (v: str) { pickerProject = v; }}
            onAttach={attachRepo}
            onOpenChange={lambda (o: bool) { pickerOpen = o; }}
            hasMore={pickerMore}
            loadingMore={pickerLoadingMore}
            onMore={moreRepos}
        />
        <ConfirmDialog
            open={confirmDisconnect}
            title="Disconnect GitHub?"
            body="Imported tasks and their links stay on the board. Flowline stops reading issues and pull requests, and every repository's automation stops with it."
            confirmLabel="Disconnect"
            busy={disconnecting}
            onConfirm={disconnect}
            onOpenChange={lambda (o: bool) { confirmDisconnect = o; }}
        />
    </SectionPanel>;
}
