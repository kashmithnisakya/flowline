impl tabFromAddress -> str {
    w: any = window;
    params: any = new(w.URLSearchParams, w.location.search);
    wanted = str(params.get("tab") or "");
    for t in AI_TABS {
        if t[0] == wanted {
            return wanted;
        }
    }
    return "agents";
}

impl anyLive(rows: list[AgentRunLine]) -> bool {
    for r in rows {
        if r.status == "queued" or r.status == "running" {
            return True;
        }
    }
    return False;
}

impl page -> JsxPage {
    has enabled: bool = False,
        enabledAt: str = "",
        items: list[ResponsibilityView] = [],
        roles: list[RoleView] = [],
        steps: list[StepView] = [],
        rows: list[AgentRunLine] = [],
        hasMore: bool = False,
        page: int = 1,
        attention: bool = False,
        runsToday: int = 0,
        dailyLimit: int = 0,
        loading: bool = True,
        failed: bool = False,
        acting: bool = False,
        tab: str = tabFromAddress(),
        tick: int = 0;

    async can with entry {
        await loadAll();
    }
    useEffect(
        lambda -> any {
            timer: any = 0;
            if anyLive(rows) {
                timer = window.setTimeout(lambda { refreshRuns() }, POLL_MS);
            }
            return lambda {
                if timer {
                    window.clearTimeout(timer);
                }
            };
        },
        [rows, tick],
    );

    async def loadAll {
        loading = True;
        failed = False;
        w: any = window;
        await together([loadShared(), loadSettings(), fetchRuns(attention, 1)]);
        loading = False;
    }
    async def reloadSettings {
        forgetWorkspace();
        loaded = await loadSettings();
        if not loaded {
            toast.error("Could not reload the AI settings");
        }
    }
    async def refreshRuns {
        await fetchRuns(attention, page);
        tick = tick + 1;
    }
    async def showMore {
        await fetchRuns(attention, page + 1);
    }
    async def fetchRuns(wanted: bool, upTo: int) {
        try {
            result = await (
                root spawn ListAgentRuns(attention=wanted, page=1, page_size=30 * upTo)
            );
            answer: AgentRunPage | None = result.reports[0] if result.reports else None;
            if answer and wanted == attention {
                rows = answer.rows;
                hasMore = answer.has_more;
                runsToday = answer.runs_today;
                dailyLimit = answer.daily_limit;
                page = upTo;
            }
        } except Exception as e {
            failed = True;
        }
    }
    async def act(runId: str, retry: bool) {
        acting = True;
        try {
            result = (await (root spawn RetryRun(run_id=runId)))
                if retry
                else (await (root spawn CancelRun(run_id=runId)));
            answer: any = result.reports[0] if result.reports else None;
            if answer and not answer["ok"] {
                toast.error(answer["message"]);
            }
            forgetWorkspace();
            await fetchRuns(attention, page);
        } except Exception as e {
            toast.error("Could not change that run");
        }
        acting = False;
    }
    async def pickFilter(wanted: bool) {
        if wanted == attention {
            return;
        }
        attention = wanted;
        rows = [];
        loading = True;
        await fetchRuns(wanted, 1);
        loading = False;
    }
    async def loadShared {
        shared = await loadWorkspace();
        roles = shared["roles"];
        steps = shared["steps"];
        if not shared["ok"] {
            failed = True;
        }
    }
    async def loadSettings -> bool {
        try {
            result = await (root spawn ListResponsibilities());
            settings: AiSettings | None = result.reports[0] if result.reports else None;
            if settings {
                enabled = settings.enabled;
                enabledAt = settings.enabled_at;
                items = settings.responsibilities;
            }
        } except Exception as e {
            failed = True;
            return False;
        }
        return True;
    }
    def pickTab(wanted: str) {
        tab = wanted;
        w: any = window;
        blank: dict[str, any] = {};
        w.history.replaceState(blank, "", "/ai?tab=" + wanted);
    }

    if failed and len(rows) == 0 and len(items) == 0 {
        return <LoadFailed title="Could not load AI" onRetry={loadAll} retrying={loading} />;
    }
    return <div className="flex min-w-0 flex-col gap-4">
        <div className="flex flex-wrap items-center gap-x-4 gap-y-2">
            <h1 className="page-title">AI</h1>
            {
                if dailyLimit > 0 {
                    <span key="used" className="num text-[12.5px] text-text-tertiary">
                        {str(runsToday) + " of " + str(dailyLimit) + " runs used today"}
                    </span>
                }
            }
            <div className="ml-auto">
                <AiSwitch
                    enabled={enabled}
                    enabledAt={enabledAt}
                    loading={loading}
                    onChanged={reloadSettings}
                />
            </div>
        </div>
        <AiTabs tab={tab} onTab={pickTab} />
        {
            if tab == "agents" {
                <AgentsPanel key="agents" onGoKeys={lambda { pickTab("models"); }} />
            } elif tab == "models" {
                <KeysPanel key="models" />
            } else {
                <div key="runs" className="flex flex-wrap items-start gap-4">
                    <div className="min-w-0 flex-[3_1_560px]">
                        <RunList
                            rows={rows}
                            attention={attention}
                            hasMore={hasMore}
                            loading={loading}
                            busy={acting}
                            aiEnabled={enabled}
                            onFilter={pickFilter}
                            onMore={showMore}
                            onRetry={lambda (id: str) { act(id, True) }}
                            onCancel={lambda (id: str) { act(id, False) }}
                        />
                    </div>
                    <div className="flex min-w-0 flex-[2_1_340px] flex-col gap-4">
                        <RolePanel
                            roles={roles}
                            steps={steps}
                            items={items}
                            aiEnabled={enabled}
                            onChanged={reloadSettings}
                        />
                        <section className="surface bg-bg-elevated" aria-label="What is sent">
                            <div className="flex min-h-11 items-center border-b px-4">
                                <h2 className="text-sm font-semibold">What is sent</h2>
                            </div>
                            <div className="px-4 py-3"><WhatIsSent /></div>
                        </section>
                        <AiStatus />
                    </div>
                </div>
            }
        }
    </div>;
}
