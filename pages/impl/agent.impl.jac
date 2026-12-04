impl page -> JsxPage {
    has agent: AgentView | None = None,
        nodes: list[dict[str, any]] = [],
        edges: list[dict[str, str]] = [],
        steps: list[StepView] = [],
        roles: list[RoleView] = [],
        models: list[list[str]] = [],
        sel: str = "",
        selEdge: str = "",
        link: str = "",
        problems: list[str] = [],
        checked: bool = False,
        dirty: bool = False,
        saving: bool = False,
        loading: bool = True,
        missing: bool = False;

    async can with entry {
        await load();
    }

    async def load {
        w: any = window;
        params: any = new(w.URLSearchParams, w.location.search);
        wanted = str(params.get("id") or "");
        try {
            shared = await loadWorkspace();
            read = await (root spawn ListAgents());
            keyed = await (root spawn ListAiKeys());
            found: AgentView | None = None;
            for a in (read.reports[0] if read.reports else []) {
                if a.id == wanted {
                    found = a;
                }
            }
            roles = shared["roles"];
            steps = shared["steps"];
            keys: any = keyed.reports[0] if keyed.reports else None;
            models = keys.models if keys else [];
            if found is None {
                missing = True;
            } else {
                agent = found;
                drawn = drawnOf(found.canvas);
                if len(drawn["nodes"]) > 0 {
                    nodes = drawn["nodes"];
                    edges = drawn["edges"];
                } else {
                    start = startCanvas(found);
                    nodes = start["nodes"];
                    edges = start["edges"];
                    dirty = True;
                }
            }
        } except Exception as e {
            toast.error("Could not load that agent");
        }
        loading = False;
    }
    async def saveSetup(wanted: list[str], event: str) {
        if agent is None {
            return;
        }
        keep = agent;
        stepsNow = wanted if (len(wanted) > 0 or event == "") else [];
        try {
            result = await (
                root spawn SaveAgent(
                    agent_id=keep.id,
                    name=keep.name,
                    role_id=keep.role_id,
                    projects=keep.projects,
                    steps=stepsNow if event == "" else [],
                    event=event,
                    tools=keep.tools,
                    access=keep.access,
                    mode=keep.mode,
                    duties=keep.duties,
                    prompt=keep.prompt,
                    rules=keep.rules,
                    model=keep.model,
                )
            );
            answer: any = result.reports[0] if result.reports else None;
            if answer and answer["ok"] {
                agent = answer["agent"];
                forgetWorkspace();
            } else {
                toast.error(answer["message"] if answer else "Could not save that");
            }
        } except Exception as e {
            toast.error("Could not save that");
        }
    }
    async def saveCanvas {
        if agent is None or saving {
            return;
        }
        saving = True;
        try {
            result = await (
                root spawn SaveAgentCanvas(agent_id=agent.id, canvas=canvasOf(nodes, edges))
            );
            answer: any = result.reports[0] if result.reports else None;
            if answer and answer["ok"] {
                agent = answer["agent"];
                dirty = False;
                toast.success("Flow saved");
            } else {
                toast.error(answer["message"] if answer else "Could not save the flow");
            }
        } except Exception as e {
            toast.error("Could not save the flow");
        }
        saving = False;
    }
    def moveNode(id: str, x: float, y: float) {
        moved: list[dict[str, any]] = [];
        for n in nodes {
            if n["id"] == id {
                moved.append({**n, "x": x, "y": y});
            } else {
                moved.append(n);
            }
        }
        nodes = moved;
    }
    def addNode(kind: str) {
        if agent is None {
            return;
        }
        made = newNode(kind, agent, len(nodes));
        nodes = nodes + [made];
        sel = made["id"];
        selEdge = "";
        dirty = True;
    }
    def setCfg(key: str, value: str) {
        changed: list[dict[str, any]] = [];
        for n in nodes {
            if n["id"] == sel {
                cfg = {**n["cfg"]};
                cfg[key] = value;
                changed.append({**n, "cfg": cfg});
            } else {
                changed.append(n);
            }
        }
        nodes = changed;
        dirty = True;
    }
    def connectFrom(id: str) {
        picked = "" if link == id else id;
        link = picked;
        if picked != "" {
            toast("Now click the round port on the left of the next node");
        }
    }
    def connectTo(id: str) {
        if link == "" or link == id {
            return;
        }
        for e in edges {
            if e["from"] == link and e["to"] == id {
                link = "";
                return;
            }
        }
        edges = edges + [{"id": nodeId(), "from": link, "to": id}];
        link = "";
        dirty = True;
    }
    def removeNode {
        keptNodes: list[dict[str, any]] = [];
        keptEdges: list[dict[str, str]] = [];
        for n in nodes {
            if n["id"] != sel {
                keptNodes.append(n);
            }
        }
        for e in edges {
            if e["from"] != sel and e["to"] != sel {
                keptEdges.append(e);
            }
        }
        nodes = keptNodes;
        edges = keptEdges;
        sel = "";
        dirty = True;
    }
    def removeEdge {
        kept: list[dict[str, str]] = [];
        for e in edges {
            if e["id"] != selEdge {
                kept.append(e);
            }
        }
        edges = kept;
        selEdge = "";
        dirty = True;
    }
    def pickNode(id: str) {
        sel = id;
        selEdge = "";
    }
    async def toggleStep(id: str) {
        if agent is None {
            return;
        }
        kept: list[str] = [];
        present = False;
        for s in agent.steps {
            if s == id {
                present = True;
            } else {
                kept.append(s);
            }
        }
        if not present {
            kept.append(id);
        }
        await saveSetup(kept, "");
    }
    def resetToSetup {
        if agent is None {
            return;
        }
        start = startCanvas(agent);
        nodes = start["nodes"];
        edges = start["edges"];
        sel = "";
        selEdge = "";
        dirty = True;
        toast("The canvas is rebuilt from the agent's setup. Save it to keep it.");
    }
    def check {
        if agent is None {
            return;
        }
        problems = flowProblems(agent, nodes, edges, models);
        checked = True;
    }

    handlers: dict[str, any] = {
        "onToggleStep": toggleStep,
        "onEvent": lambda (v: str) { saveSetup([], v) },
        "onCfg": setCfg,
        "onDeleteNode": removeNode,
        "onDeleteEdge": removeEdge,
    };

    if missing {
        return <LoadFailed
            title="That agent is gone"
            onRetry={lambda { window.location.href = "/ai"; }}
            retrying={False}
        />;
    }
    if agent is None or loading {
        return <Skeleton className="h-[520px] w-full" />;
    }
    status = statusOf(agent, models);
    return <div className="flex min-w-0 flex-col gap-3">
        <div className="flex flex-wrap items-center gap-2">
            <Link
                to="/ai?tab=agents"
                className="inline-flex h-7 items-center rounded-sm px-2 text-[13px] text-muted-foreground hover:bg-accent"
            >
                    Back to agents
                </Link>
            <AiMark />
            <h1 className="page-title">{agent.name}</h1>
            <span className="chip text-[12px] text-muted-foreground">
                {roleName(roles, agent.role_id)}
            </span>
            <span className="text-[12px] text-muted-foreground">
                {modelLabel(agent.model, models)}
            </span>
            <span className={"ai-chip " + ("" if status[1] == "warn" else "ai-chip-settled")}>
                {status[0]}
            </span>
            {
                if dirty {
                    <span key="dirty" className="text-[12px] text-muted-foreground">
                        Unsaved changes
                    </span>
                }
            }
            <div className="ml-auto flex gap-2">
                <Button variant="outline" onClick={lambda { resetToSetup(); }}>
                        Reset to setup
                    </Button>
                <Button variant="outline" onClick={lambda { check(); }}>
                        Check flow
                    </Button>
                <Button disabled={saving} onClick={lambda { saveCanvas() }}>
                        Save flow
                    </Button>
            </div>
        </div>
        <div className="grid gap-3 lg:grid-cols-[150px_minmax(0,1fr)_290px]">
            <CanvasPalette onAdd={addNode} />
            <AgentCanvas
                agent={agent}
                nodes={nodes}
                edges={edges}
                steps={steps}
                roles={roles}
                sel={sel}
                selEdge={selEdge}
                link={link}
                states={{}}
                onSelect={pickNode}
                onMove={moveNode}
                onDropped={lambda { dirty = True; }}
                onOut={connectFrom}
                onIn={connectTo}
                onEdge={lambda (id: str) {
                    selEdge = id;
                    sel = "";
                }}
            />
            <aside className="surface p-3" aria-label="Selected node">
                <NodeInspector
                    agent={agent}
                    item={findNode(nodes, sel)}
                    edgeOn={selEdge != ""}
                    steps={steps}
                    roles={roles}
                    handlers={handlers}
                />
            </aside>
        </div>
        {
            if checked {
                <section key="checks" className="surface p-3" aria-label="Flow check">
                    {
                        if len(problems) == 0 {
                            <p key="fine" className="text-sm">
                            Nothing stops this flow from running.
                        </p>
                        } else {
                            <ul key="list" className="flex list-disc flex-col gap-1 pl-5 text-sm">
                                {
                                    for p in problems {
                                        <li key={p}>{p}</li>
                                    }
                                }
                            </ul>
                        }
                    }
                </section>
            }
        }
    </div>;
}
