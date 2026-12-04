impl RolesSection(
    members: list[MemberView] = [],
    roles: list[RoleView] = [],
    steps: list[StepView] = [],
    loading: bool = False,
    onChanged: Callable[[], any] = None,
    onPeople: Callable[[], any] = None,
    responsibilities: list[ResponsibilityView] = [],
) -> JsxElement {
    has saving: bool = False,
        busy: bool = False,
        adding: bool = False,
        newRole: str = "",
        newBlurb: str = "",
        editingRole: str = "",
        editName: str = "",
        editBlurb: str = "",
        deleteTarget: str = "";

    async def refresh {
        forgetWorkspace();
        if onChanged {
            await onChanged();
        }
    }
    async def addRole {
        draft = newRole.strip();
        said = newBlurb.strip();
        if not draft or saving {
            return;
        }
        saving = True;
        try {
            if said {
                await (root spawn SaveRole(name=draft, blurb=said, touch_blurb=True));
            } else {
                await (root spawn SaveRole(name=draft));
            }
            newRole = "";
            newBlurb = "";
            adding = False;
            await refresh();
        } except Exception as e {
            toast.error("Could not add that role");
        }
        saving = False;
    }
    async def saveEdit {
        was = editingRole;
        wanted = editName.strip();
        said = editBlurb.strip();
        if not was or not wanted or saving {
            return;
        }
        saving = True;
        try {
            result = await (
                root spawn SaveRole(name=was, new_name=wanted, blurb=said, touch_blurb=True)
            );
            resp = result.reports[0] if result.reports else None;
            if resp and not resp["ok"] {
                toast.error("A role with that name already exists");
            } else {
                editingRole = "";
                await refresh();
            }
        } except Exception as e {
            toast.error("Could not save that role");
        }
        saving = False;
    }
    async def removeRole {
        name = deleteTarget;
        if not name or busy {
            return;
        }
        busy = True;
        try {
            await (root spawn DeleteRole(name=name));
            deleteTarget = "";
            await refresh();
            toast.success("Role deleted");
        } except Exception as e {
            toast.error("Could not delete that role");
        }
        busy = False;
    }
    async def setHolders(role: str, wanted: list[str], undoable: bool) {
        before: list[str] = [];
        changes = 0;
        try {
            for m in members {
                if not m.active {
                    continue;
                }
                had = role in m.roles;
                if had {
                    before.append(m.id);
                }
                wants = m.id in wanted;
                if had == wants {
                    continue;
                }
                changes = changes + 1;
                next: list[str] = [r for r in m.roles if r != role];
                if wants {
                    next = next + [role];
                }
                await (root spawn SetMemberRoles(member_id=m.id, roles=next));
            }
            if changes == 0 {
                return;
            }
            await refresh();
            if undoable {
                toast.success(
                    role + " updated",
                    {
                        "action": {
                            "label": "Undo",
                            "onClick": lambda { setHolders(role, before, False) },
                        },
                    },
                );
            }
        } except Exception as e {
            toast.error("Could not change who holds " + role);
        }
    }
    def startEdit(name: str, blurb: str) {
        adding = False;
        editingRole = name;
        editName = name;
        editBlurb = blurb;
    }
    def startAdd {
        editingRole = "";
        newRole = "";
        newBlurb = "";
        adding = True;
    }

    active = [m for m in members if m.active];
    memberIds: list[str] = [];
    memberNames: list[str] = [];
    for m in active {
        memberIds.append(m.id);
        memberNames.append(m.name);
    }
    known: list[str] = [];
    cards: list[dict[str, str]] = [];
    for r in roles {
        known.append(r.name);
        cards.append({"id": r.id, "name": r.name, "blurb": r.blurb, "color": r.color});
    }
    for m in active {
        for held in m.roles {
            if held not in known {
                known.append(held);
                cards.append({"id": "", "name": held, "blurb": "", "color": ""});
            }
        }
    }
    holdersOf: dict[str, list[str]] = {};
    for name in known {
        ids: list[str] = [];
        for m in active {
            if name in m.roles {
                ids.append(m.id);
            }
        }
        holdersOf[name] = ids;
    }
    unplaced: list[str] = [];
    for m in active {
        if len(m.roles) == 0 {
            unplaced.append(m.name);
        }
    }
    deleteCount = len(holdersOf[deleteTarget]) if deleteTarget in holdersOf else 0;

    return <SectionPanel
        section="roles"
        title="Roles"
        count={"" if loading else str(len(cards))}
        flush={True}
        actions={<Button size="sm" variant="outline" onClick={startAdd}><IconPlus />
                Add role
            </Button>}
    >
        <Reveal ready={not loading} frame={<RolesFrame />}>
            <div key="rows">
                <RolesHeads className={"md:grid" if len(cards) > 0 else ""} />
                {
                    if adding {
                        <div key="add" className="border-b px-3 py-2.5">
                            <RoleForm
                                name={newRole}
                                blurb={newBlurb}
                                submitLabel="Add role"
                                saving={saving}
                                onName={lambda (v: str) { newRole = v; }}
                                onBlurb={lambda (v: str) { newBlurb = v; }}
                                onSubmit={addRole}
                                onCancel={lambda { adding = False; }}
                            />
                        </div>
                    }
                }
                {
                    if len(cards) == 0 and not adding {
                        <p
                            key="empty"
                            className="px-3 py-10 text-center text-sm text-muted-foreground"
                        >
                            No roles yet. Add one, or apply a flow line template that brings its own.
                        </p>
                    }
                }
                <ul className="divide-y">
                    {
                        for card in cards {
                            <li
                                key={card["name"]}
                                className="px-3 py-2.5 transition-colors duration-150 hover:bg-accent md:py-2"
                            >
                                {
                                    if editingRole == card["name"] {
                                        <RoleForm
                                            key="edit"
                                            name={editName}
                                            blurb={editBlurb}
                                            submitLabel="Save"
                                            saving={saving}
                                            onName={lambda (v: str) { editName = v; }}
                                            onBlurb={lambda (v: str) { editBlurb = v; }}
                                            onSubmit={saveEdit}
                                            onCancel={lambda { editingRole = ""; }}
                                        />
                                    } else {
                                        <RoleRow
                                            key="row"
                                            card={card}
                                            steps={steps}
                                            items={[x for x in responsibilities if x.role_id == card["id"]]}
                                            memberIds={memberIds}
                                            memberNames={memberNames}
                                            holders={holdersOf[card["name"]]}
                                            onPeople={onPeople}
                                            onHolders={lambda (next: list[str]) { setHolders(card["name"], next, True) }}
                                            onRename={lambda { startEdit(card["name"], card["blurb"]); }}
                                            onDelete={lambda { deleteTarget = card["name"]; }}
                                        />
                                    }
                                }
                            </li>
                        }
                    }
                </ul>
            </div>
        </Reveal>
        {
            if len(unplaced) > 0 {
                <p
                    key="unplaced"
                    className="border-t px-3 py-2.5 text-[13px] text-muted-foreground"
                >{"No role yet: " + ", ".join(unplaced)}</p>
            }
        }
        <ConfirmDialog
            open={bool(deleteTarget)}
            title={"Delete the " + deleteTarget + " role?"}
            body={"It comes off " + str(deleteCount) + (" person" if deleteCount == 1 else " people") + " and any flow line step that names it as owner. Nothing else changes."}
            confirmLabel="Delete role"
            busy={busy}
            onConfirm={removeRole}
            onOpenChange={lambda (o: bool) {
                if not o {
                    deleteTarget = "";
                }
            }}
        />
    </SectionPanel>;
}
