impl AgentsPanel(onGoKeys: Callable[[], any]) -> JsxElement {
    has agents: list[AgentView] = [],
        roles: list[RoleView] = [],
        steps: list[StepView] = [],
        projects: list[Project] = [],
        models: list[list[str]] = [],
        defaultModel: str = "",
        loading: bool = True,
        open: bool = False,
        editing: bool = False,
        step: int = 0,
        draft: dict[str, any] = blankAgent(""),
        saving: bool = False,
        busyId: str = "";

    async can with entry {
        await load();
    }

    async def load {
        try {
            shared = await loadWorkspace();
            read = await (root spawn ListAgents());
            keyed = await (root spawn ListAiKeys());
            agents = read.reports[0] if read.reports else [];
            roles = shared["roles"];
            steps = shared["steps"];
            projects = shared["projects"];
            keys: any = keyed.reports[0] if keyed.reports else None;
            if keys {
                models = keys.models;
                defaultModel = keys.default_model;
            }
        } except Exception as e {
            toast.error("Could not load the agents");
        }
        loading = False;
    }
    async def save {
        if saving {
            return;
        }
        saving = True;
        try {
            result = await (
                root spawn SaveAgent(
                    agent_id=draft["id"],
                    name=draft["name"],
                    role_id=draft["role_id"],
                    projects=draft["projects"],
                    steps=draft["steps"],
                    event=draft["event"],
                    tools=draft["tools"],
                    access=draft["access"],
                    mode=draft["mode"],
                    duties=draft["duties"],
                    prompt=draft["prompt"],
                    rules=draft["rules"],
                    model=draft["model"],
                )
            );
            answer: any = result.reports[0] if result.reports else None;
            if answer and answer["ok"] {
                open = False;
                made = answer["agent"];
                forgetWorkspace();
                await load();
                if editing {
                    toast.success("Saved " + made.name);
                } else {
                    navigate("/agent?id=" + made.id);
                }
            } else {
                toast.error(answer["message"] if answer else "Could not save that agent");
            }
        } except Exception as e {
            toast.error("Could not save that agent");
        }
        saving = False;
    }
    async def toggle(id: str, wanted: bool) {
        busyId = id;
        try {
            result = await (root spawn SetAgentEnabled(agent_id=id, enabled=wanted));
            answer: any = result.reports[0] if result.reports else None;
            if answer and not answer["ok"] {
                toast.error(answer["message"]);
            }
            forgetWorkspace();
            await load();
        } except Exception as e {
            toast.error("Could not change that agent");
        }
        busyId = "";
    }
    async def remove(target: AgentView) {
        busyId = target.id;
        try {
            await (root spawn DeleteAgent(agent_id=target.id));
            forgetWorkspace();
            await load();
            toast.success("Agent deleted");
        } except Exception as e {
            toast.error("Could not delete that agent");
        }
        busyId = "";
    }
    async def makeForEveryRole {
        saving = True;
        made = 0;
        try {
            for r in roles {
                if not agentOf(agents, r.id) {
                    seed = seedFor(r.id, r.name, steps, defaultModel);
                    await (
                        root spawn SaveAgent(
                            name=seed["name"],
                            role_id=r.id,
                            projects=[],
                            steps=seed["steps"],
                            event=seed["event"],
                            tools=seed["tools"],
                            access=seed["access"],
                            mode="suggest",
                            duties=seed["duties"],
                            prompt=seed["prompt"],
                            rules=seed["rules"],
                            model=defaultModel,
                        )
                    );
                    made = made + 1;
                }
            }
            open = False;
            await load();
            toast.success(
                "Created " + str(made) + " agents. Pick a model for each, then turn them on."
            );
        } except Exception as e {
            toast.error("Could not create the agents");
        }
        saving = False;
    }
    def startCreate {
        draft = blankAgent(defaultModel);
        editing = False;
        step = 0;
        open = True;
    }
    def startEdit(a: AgentView) {
        draft = draftOf(a);
        editing = True;
        step = 0;
        open = True;
    }
    def setField(key: str, value: any) {
        updated = {**draft};
        updated[key] = value;
        draft = updated;
    }
    def pickRole(id: str) {
        updated = {**draft};
        updated["role_id"] = id;
        for r in roles {
            if r.id == id and (draft["name"] == "" or draft["name"].endswith(" agent")) {
                updated["name"] = r.name + " agent";
            }
        }
        draft = updated;
        if not editing {
            picked = {**updated};
            for r in roles {
                if r.id == id {
                    picked["duties"] = [];
                }
            }
            draft = picked;
        }
    }
    def toggleDuty(key: str) {
        held: list[str] = draft["duties"];
        kept: list[str] = [];
        present = False;
        for x in held {
            if x == key {
                present = True;
            } else {
                kept.append(x);
            }
        }
        if not present {
            kept.append(key);
        }
        updated = {**draft};
        updated["duties"] = kept;
        draft = applyDuties(updated, steps);
    }
    def flip(key: str, id: str) {
        held: list[str] = draft[key];
        kept: list[str] = [];
        present = False;
        for x in held {
            if x == id {
                present = True;
            } else {
                kept.append(x);
            }
        }
        if not present {
            kept.append(id);
        }
        updated = {**draft};
        updated[key] = kept;
        if key == "steps" {
            updated["event"] = "";
        }
        draft = updated;
    }
    def setAccess(kind: str, on: bool) {
        draft = withAccess(draft, kind, on);
    }
    def toggleTool(key: str) {
        kept: list[str] = [];
        present = False;
        for x in draft["tools"] {
            if x == key {
                present = True;
            } else {
                kept.append(x);
            }
        }
        if not present {
            kept.append(key);
        }
        updated = {**draft};
        updated["tools"] = kept;
        draft = updated;
    }
    async def next {
        if step < 4 {
            step = step + 1;
            return;
        }
        await save();
    }
    def back {
        if step > 0 {
            step = step - 1;
        } else {
            open = False;
        }
    }
    def makeHandlers -> dict[str, any] {
        return {
            "onOpenChange": lambda (o: bool) { open = o; },
            "onField": setField,
            "onPickRole": pickRole,
            "onAllRoles": lambda { makeForEveryRole() },
            "onToggleStep": lambda (id: str) { flip("steps", id); },
            "onToggleProject": lambda (id: str) { flip("projects", id); },
            "onToggleDuty": toggleDuty,
            "onAccess": setAccess,
            "onToggleTool": toggleTool,
            "onGoKeys": lambda {
                open = False;
                launch(onGoKeys());
            },
            "onNext": next,
            "onBack": back,
        };
    }

    handlers = makeHandlers();

    return <div className="flex flex-col gap-3">
        <div className="flex items-center gap-3">
            <p className="text-sm text-muted-foreground">
                    Each agent plays one role and works on your own API key.
                </p>
            <Button className="ml-auto" onClick={lambda { startCreate(); }}>
                    Create agent
                </Button>
        </div>
        <AgentTable
            agents={agents}
            roles={roles}
            steps={steps}
            models={models}
            busyId={busyId}
            loading={loading}
            onCreate={startCreate}
            onToggle={toggle}
            onEdit={startEdit}
            onDelete={remove}
        />
        <AgentDialog
            open={open}
            editing={editing}
            step={step}
            draft={draft}
            roles={roles}
            steps={steps}
            projects={projects}
            models={models}
            saving={saving}
            handlers={handlers}
        />
    </div>;
}
