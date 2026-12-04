impl runName(key: str) -> str {
    for known in AI_RESPONSIBILITIES {
        if known["key"] == key {
            return known["name"];
        }
    }
    return key;
}

impl anyOpen(list_: list[AgentRunView]) -> bool {
    for r in list_ {
        if r.status == "queued" or r.status == "running" {
            return True;
        }
    }
    return False;
}

impl AgentRuns(
    taskId: str, refreshKey: str = "", onSettled: Callable[[], any] = None
) -> JsxElement {
    has runs: list[AgentRunView] = [],
        tick: int = 0,
        busy: bool = False,
        wasOpen: Ref[bool] = Ref(True),
        showAll: bool = False;

    async can with (taskId, refreshKey, tick) entry {
        got: list[AgentRunView] = [];
        try {
            result = await (root spawn ListRuns(task_id=taskId));
            got = result.reports[0] if result.reports else [];
        } except Exception as e {
            return;
        }
        runs = got;
        live = anyOpen(got);
        if wasOpen.current and not live and len(got) > 0 and onSettled {
            launch(onSettled());
        }
        wasOpen.current = live;
    }

    useEffect(
        lambda -> any {
            timer: any = 0;
            if anyOpen(runs) {
                timer = window.setTimeout(lambda { tick = tick + 1; }, POLL_RUNS_MS);
            }
            return lambda {
                if timer {
                    window.clearTimeout(timer);
                }
            };
        },
        [runs],
    );

    async def act(runId: str, retry: bool) {
        busy = True;
        sent = True;
        try {
            if retry {
                await (root spawn RetryRun(run_id=runId));
            } else {
                await (root spawn CancelRun(run_id=runId));
            }
        } except Exception as e {
            sent = False;
        }
        busy = False;
        if sent {
            wasOpen.current = True;
        }
        tick = tick + 1;
    }

    shown = runs if showAll else runs[:1];
    return <section className="grid gap-2" hidden={len(runs) == 0} aria-label="AI reviews">
        <ul className="grid gap-2">
            {
                for run in shown {
                    <AgentRunRow
                        key={run.id}
                        run={run}
                        name={runName(run.key)}
                        busy={busy}
                        onRetry={lambda (id: str) { act(id, True) }}
                        onCancel={lambda (id: str) { act(id, False) }}
                    />
                }
            }
        </ul>
        {
            if len(runs) > 1 {
                <button
                    key="more"
                    type="button"
                    className="justify-self-start text-[12.5px] text-text-secondary underline underline-offset-2 hover:text-text-primary"
                    onClick={lambda { showAll = not showAll; }}
                >
                    {"Show only the latest"
                        if showAll
                        else "Show " + str(len(runs) - 1) + " earlier"}
                </button>
            }
        }
    </section>;
}
