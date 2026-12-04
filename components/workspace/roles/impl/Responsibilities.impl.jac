impl Responsibilities(
    roleId: str,
    roleName: str,
    items: list[ResponsibilityView],
    steps: list[StepView],
    aiEnabled: bool,
    onChanged: Callable[[], any],
    onOrganization: Callable[[], any],
) -> JsxElement {
    has editorOpen: bool = False,
        editingId: str = "",
        form: dict[str, str] = BLANK,
        picked: list[str] = [],
        saving: bool = False;

    def openNew(key: str) {
        editingId = "";
        fresh = {**BLANK};
        fresh["key"] = key;
        form = fresh;
        picked = [];
        editorOpen = True;
    }
    def openEdit(r: ResponsibilityView) {
        editingId = r.id;
        form = {
            "key": r.key,
            "instructions": r.instructions,
            "mode": r.mode,
            "model": r.model,
            "enabled": "yes" if r.enabled else "",
        };
        picked = r.on_steps;
        editorOpen = True;
    }
    def setField(name: str, value: str) {
        updated = {**form};
        updated[name] = value;
        form = updated;
    }
    def toggleStep(stepId: str) {
        if stepId in picked {
            picked = [p for p in picked if p != stepId];
        } else {
            picked = picked + [stepId];
        }
    }
    def nameOf(key: str) -> str {
        for known in AI_RESPONSIBILITIES {
            if known["key"] == key {
                return known["name"];
            }
        }
        return key;
    }
    def whereOf(r: ResponsibilityView) -> str {
        names: list[str] = [];
        for one in steps {
            if one.id in r.on_steps {
                names.append(one.name);
            }
        }
        place = ("on " + ", ".join(names)) if len(names) > 0 else "on every step it owns";
        reach = "may request changes" if r.mode == "request_changes" else "comments only";
        return place + " · " + reach + ("" if r.enabled else " · off");
    }
    async def save {
        if saving {
            return;
        }
        saving = True;
        try {
            result = await (
                root spawn SaveResponsibility(
                    responsibility_id=editingId,
                    role_id=roleId,
                    key=form["key"],
                    enabled=form["enabled"] == "yes",
                    on_steps=picked,
                    instructions=form["instructions"],
                    mode=form["mode"],
                    model=form["model"],
                )
            );
            answer: any = result.reports[0] if result.reports else None;
            if answer and answer["ok"] {
                editorOpen = False;
                await onChanged();
                toast.success("Saved " + nameOf(form["key"]).lower() + " for " + roleName);
            } else {
                toast.error(answer["message"] if answer else "Could not save that");
            }
        } except Exception as e {
            toast.error("Could not save that");
        }
        saving = False;
    }
    async def remove {
        if saving or not editingId {
            return;
        }
        saving = True;
        try {
            await (root spawn DeleteResponsibility(responsibility_id=editingId));
            editorOpen = False;
            await onChanged();
            toast.success("Removed " + nameOf(form["key"]).lower() + " from " + roleName);
        } except Exception as e {
            toast.error("Could not remove that");
        }
        saving = False;
    }
    async def flip(r: ResponsibilityView, wanted: bool) {
        try {
            result = await (
                root spawn SaveResponsibility(
                    responsibility_id=r.id,
                    role_id=roleId,
                    key=r.key,
                    enabled=wanted,
                    on_steps=r.on_steps,
                    instructions=r.instructions,
                    mode=r.mode,
                    model=r.model,
                )
            );
            answer: any = result.reports[0] if result.reports else None;
            if answer and answer["ok"] {
                await onChanged();
            } else {
                toast.error("Could not change that");
            }
        } except Exception as e {
            toast.error("Could not change that");
        }
    }

    owned = [s for s in steps if s.owner == roleName];
    held = [r.key for r in items];
    addable = [c for c in AI_RESPONSIBILITIES if c["key"] not in held];
    return <div className="mt-2 flex flex-col gap-1.5">
        {
            for r in items {
                <ResponsibilityLine
                    key={r.id}
                    label={"AI " + nameOf(r.key).lower()}
                    detail={whereOf(r)}
                    enabled={r.enabled}
                    paused={not aiEnabled and r.enabled}
                    switchLabel={nameOf(r.key) + " for " + roleName}
                    onToggle={lambda (v: bool) { flip(r, v) }}
                    onOpen={lambda { openEdit(r); }}
                    onOrganization={onOrganization}
                />
            }
        }
        {
            if len(addable) > 0 {
                <AddResponsibility key="add" entries={addable} onAdd={openNew} />
            }
        }
        <ResponsibilityEditor
            open={editorOpen}
            editing={bool(editingId)}
            title={nameOf(form["key"]) + " for " + roleName}
            form={form}
            picked={picked}
            steps={owned}
            saving={saving}
            onField={setField}
            onToggleStep={toggleStep}
            onOpenChange={lambda (o: bool) { editorOpen = o; }}
            onSave={save}
            onDelete={remove}
        />
    </div>;
}
