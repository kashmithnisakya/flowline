impl tool_kind(key: str) -> str {
    for t in AGENT_TOOLS {
        if t["key"] == key {
            return t["kind"];
        }
    }
    return "";
}

impl kept_ids(holder: Root, ids: list[str], steps: bool) -> list[str] {
    out: list[str] = [];
    for rid in ids {
        target = resolve(rid);
        fits = isinstance(target, WorkflowStep) if steps else isinstance(target, Project);
        if fits and owned(holder, target) and jid(target) not in out {
            out.append(jid(target));
        }
    }
    return out;
}

impl setup_problem(holder: Root, f: dict[str, any]) -> dict[str, any] {
    name: str = f["name"];
    event: str = f["event"];
    tools: list[str] = f["tools"];
    access: dict[str, bool] = f["access"];
    model: str = f["model"];
    if not name.strip() or len(name.strip()) > AGENT_SETUP["name"] {
        return refusal("bad_name", "Give the agent a name of up to 80 characters.");
    }
    role = resolve(f["role_id"]);
    if not isinstance(role, Role) or not owned(holder, role) {
        return refusal("bad_role", "Pick one of the workspace's roles.");
    }
    if event not in [e[0] for e in AGENT_EVENTS] {
        return refusal("bad_event", "That event is not one an agent can wake on.");
    }
    if f["mode"] not in AGENT_MODES {
        return refusal("bad_mode", "Mode is suggest or apply.");
    }
    if len(f["prompt"]) > AGENT_SETUP["prompt"] or len(f["rules"]) > AGENT_SETUP["rules"] {
        return refusal("too_long", "The prompt or the rules are too long.");
    }
    seen: list[str] = [];
    for t in tools {
        kind = tool_kind(t);
        if not kind or t in seen {
            return refusal("bad_tool", "Unknown or repeated tool " + t + ".");
        }
        seen.append(t);
        if kind != "read" and not access.get(kind, False) {
            return refusal("no_access", t + " needs " + kind + " access.");
        }
    }
    if model {
        pk = model.split(":", 1)[0];
        name_ = model.split(":", 1)[1] if ":" in model else "";
        info = provider_info(pk);
        if not info or not name_ or len(name_) > 100 {
            return refusal("bad_model", "Pick a model from the list.");
        }
        if pk != "custom" and name_ not in info["models"] {
            return refusal("bad_model", "Pick a model from the list.");
        }
    }
    return {};
}

impl model_ready(holder: Root, model: str) -> bool {
    return model in [m[0] for m in read_keys(holder).models];
}

impl oldest_first(a: Agent) -> str {
    return a.created_at + jid(a);
}

impl ListAgents.start with Root entry {
    visit [here --> [?:Agents]] else {
        report [];
    }
}

impl ListAgents.read with Agents entry {
    rows = [a for a in [here --> [?:Agent]]];
    rows.sort(key=oldest_first);
    report [agent_view(a) for a in rows];
    disengage;
}

impl SaveAgent.start with Root entry {
    problem = setup_problem(
        here,
        {
            "name": self.name,
            "role_id": self.role_id,
            "event": self.event,
            "tools": self.tools,
            "access": self.access,
            "mode": self.mode,
            "prompt": self.prompt,
            "rules": self.rules,
            "model": self.model,
        },
    );
    if problem {
        report problem;
        disengage;
    }
    if not self.agent_id {
        if len([here --> [?:Agents] --> [?:Agent]]) >= AGENT_SETUP["max_agents"] {
            report refusal("too_many", "A workspace holds up to 30 agents.");
            disengage;
        }
        visit agents_box(here);
        return;
    }
    target = resolve(self.agent_id);
    if isinstance(target, Agent) and owned(here, target) {
        chosen: Agent = target;
        visit [chosen];
    } else {
        report refusal("not_found", "Unknown agent.");
    }
}

impl SaveAgent.create with Agents entry {
    made = here ++> Agent(name=self.name.strip(), created_at=now_iso());
    on_attached(root, made);
    self.apply(root, made);
    report {"ok": True, "agent": encode(agent_view(made))};
    disengage;
}

impl SaveAgent.update with Agent entry {
    self.apply(root, here);
    report {"ok": True, "agent": encode(agent_view(here))};
    disengage;
}

impl SaveAgent.apply(holder: Root, a: Agent) {
    a.name = self.name.strip();
    a.role_id = self.role_id;
    a.projects = kept_ids(holder, self.projects, False);
    a.steps = kept_ids(holder, self.steps, True);
    a.event = self.event;
    a.tools = list(self.tools);
    a.access = {
        "suggest": bool(self.access.get("suggest", False)),
        "write": bool(self.access.get("write", False)),
    };
    a.mode = self.mode;
    a.duties = [d for d in self.duties if len(d) <= 40][:12];
    a.prompt = self.prompt.strip();
    a.rules = self.rules.strip();
    a.model = self.model;
    if a.enabled and not model_ready(holder, a.model) {
        a.enabled = False;
    }
    a.updated_at = now_iso();
}

impl SetAgentEnabled.start with Root entry {
    target = resolve(self.agent_id);
    if isinstance(target, Agent) and owned(here, target) {
        chosen: Agent = target;
        visit [chosen];
    } else {
        report refusal("not_found", "Unknown agent.");
    }
}

impl SetAgentEnabled.flip with Agent entry {
    if self.enabled and not model_ready(root, here.model) {
        report refusal(
            "no_model", "Choose a model whose provider has a key under Models and keys first."
        );
        disengage;
    }
    here.enabled = self.enabled;
    here.updated_at = now_iso();
    report {"ok": True, "agent": encode(agent_view(here))};
    disengage;
}

impl clean_canvas(raw: Canvas) -> Canvas {
    nodes: list[CanvasNode] = [];
    ids: list[str] = [];
    for n in raw.nodes[:AGENT_SETUP["nodes"]] {
        nid = n.id[:40];
        if not nid or nid in ids or n.kind not in AGENT_NODE_TYPES {
            continue;
        }
        keep: dict[str, str] = {};
        tool = n.cfg.get("tool", "");
        if tool and tool_kind(tool) {
            keep["tool"] = tool;
        }
        for field in ["text", "expr", "who"] {
            if field in n.cfg {
                keep[field] = n.cfg[field][:AGENT_SETUP["node_text"]];
            }
        }
        ids.append(nid);
        nodes.append(
            CanvasNode(
                id=nid, kind=n.kind, x=max(0, min(4000, n.x)), y=max(0, min(4000, n.y)), cfg=keep
            ),
        );
    }
    edges: list[CanvasEdge] = [];
    for e in raw.edges[:AGENT_SETUP["edges"]] {
        if e.src in ids and e.dst in ids and e.src != e.dst {
            edges.append(CanvasEdge(id=(e.id or e.src + ">" + e.dst)[:60], src=e.src, dst=e.dst));
        }
    }
    return Canvas(nodes=nodes, edges=edges);
}

impl SaveAgentCanvas.start with Root entry {
    target = resolve(self.agent_id);
    if isinstance(target, Agent) and owned(here, target) {
        chosen: Agent = target;
        visit [chosen];
    } else {
        report refusal("not_found", "Unknown agent.");
    }
}

impl SaveAgentCanvas.save with Agent entry {
    here.canvas = clean_canvas(self.canvas);
    here.updated_at = now_iso();
    report {"ok": True, "agent": encode(agent_view(here))};
    disengage;
}

impl DeleteAgent.start with Root entry {
    target = resolve(self.agent_id);
    if isinstance(target, Agent) and owned(here, target) {
        chosen: Agent = target;
        visit [chosen];
    } else {
        report refusal("not_found", "Unknown agent.");
    }
}

impl DeleteAgent.remove with Agent entry {
    gone = jid(here);
    doomed = here;
    del doomed;
    report {"ok": True, "deleted": gone};
    disengage;
}
