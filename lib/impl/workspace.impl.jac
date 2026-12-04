impl emptyWorkspace -> dict[str, any] {
    return {
        "ok": False,
        "members": [],
        "projects": [],
        "steps": [],
        "repos": [],
        "roles": [],
        "filter_sets": [],
        "github_connected": False,
        "flow_name": "Flow line",
        "template_key": "",
        "github": None,
        "webhook_live": False,
        "ai_open": 0,
    };
}

impl shapeOf(view: any) -> dict[str, any] {
    return {
        "ok": True,
        "members": view.members,
        "projects": view.projects,
        "steps": view.steps,
        "repos": view.repos,
        "roles": view.roles,
        "filter_sets": view.filter_sets,
        "github_connected": view.github_connected,
        "flow_name": view.flow_name,
        "template_key": view.template_key,
        "github": view.github,
        "webhook_live": view.webhook_live,
        "ai_open": view.ai_open,
    };
}

impl rememberWorkspace(view: any) {
    d = new(Date);
    CACHE["view"] = shapeOf(view);
    CACHE["at"] = d.getTime();
    w: any = window;
    w.dispatchEvent(new(w.CustomEvent, "flowline:workspace"));
}

impl cachedProjects -> list[any] {
    view: any = CACHE["view"];
    return view["projects"] if view else [];
}

impl cachedAiOpen -> int {
    view: any = CACHE["view"];
    return view["ai_open"] if view else 0;
}

impl forgetWorkspace {
    CACHE["view"] = None;
    CACHE["at"] = 0.0;
    CACHE["promise"] = None;
}

impl fresh -> bool {
    if CACHE["view"] is None {
        return False;
    }
    d = new(Date);
    return (d.getTime() as float) - (CACHE["at"] as float) < TTL_MS;
}

impl fetchWorkspace -> dict[str, any] {
    try {
        result = await (root spawn GetWorkspace());
        view: any = result.reports[0] if result.reports else None;
        if not view {
            return emptyWorkspace();
        }
        rememberWorkspace(view);
        return shapeOf(view);
    } except Exception as e {
        return emptyWorkspace();
    }
}

impl loadWorkspace -> dict[str, any] {
    if fresh() {
        return CACHE["view"];
    }
    if not CACHE["promise"] {
        CACHE["promise"] = shared(fetchWorkspace());
    }
    promise: any = CACHE["promise"];
    held: Kept = await promise;
    if CACHE["promise"] == promise {
        CACHE["promise"] = None;
    }
    return held.value;
}
