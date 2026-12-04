impl page -> JsxPage {
    has members: list[MemberView] = [],
        projects: list[Project] = [],
        roles: list[RoleView] = [],
        repos: list[RepoView] = [],
        steps: list[StepView] = [],
        loading: bool = True,
        aiItems: list[ResponsibilityView] = [],
        readRound: int = 0,
        current: str = currentFromAddress(),
        dialogOpen: bool = False,
        editingId: str = "",
        form: dict[str, str] = BLANK_MEMBER,
        mRoles: list[str] = [],
        mTags: list[str] = [],
        mProjects: list[str] = [],
        archiveId: str = "",
        archiveName: str = "",
        archiving: bool = False,
        saving: bool = False;

    location = useLocation();

    async can with entry {
        await loadAll();
    }
    useEffect(
        lambda {
            wanted = askedSection(str(location.pathname), str(location.search));
            if wanted {
                current = wanted;
            }
        },
        [location.key],
    );

    async def loadAll {
        w: any = window;
        await together([loadRoster(), loadAi()]);
        loading = False;
        readRound = readRound + 1;
    }
    async def loadRoster {
        try {
            ws = await loadWorkspace();
            if ws["ok"] {
                members = ws["members"];
                projects = ws["projects"];
                roles = ws["roles"];
                repos = ws["repos"];
                steps = ws["steps"];
            } else {
                toast.error("Could not load the workspace");
            }
        } except Exception as e {
            toast.error("Could not load the workspace");
        }
    }
    async def loadAi {
        try {
            result = await (root spawn ListResponsibilities());
            settings: AiSettings | None = result.reports[0] if result.reports else None;
            if settings {
                aiItems = settings.responsibilities;
            }
        } except Exception as e {
            toast.error("Could not load the AI settings");
        }
    }
    async def saveMember {
        first = form["first_name"].strip();
        if not first {
            return;
        }
        saving = True;
        roleList = mRoles;
        draft = form["roleDraft"].strip();
        if draft and draft not in roleList {
            roleList = roleList + [draft];
        }
        try {
            result = await (
                root spawn SaveMember(
                    member_id=editingId,
                    first_name=first,
                    last_name=form["last_name"].strip(),
                    roles=roleList,
                    email=form["email"].strip(),
                    github_username=form["github"].strip(),
                    tags=mTags,
                    color=form["color"],
                )
            );
            saved = result.reports[0] if result.reports else None;
            if saved {
                before = saved.project_ids;
                for pid in mProjects {
                    if pid not in before {
                        await (root spawn AssignToProject(member_id=saved.id, project_id=pid));
                    }
                }
                for pid in before {
                    if pid not in mProjects {
                        await (root spawn UnassignFromProject(member_id=saved.id, project_id=pid));
                    }
                }
            }
            forgetWorkspace();
            dialogOpen = False;
            await loadAll();
        } except Exception as e {
            toast.error("Could not save that person");
        }
        saving = False;
    }
    async def archiveMember {
        target = archiveId;
        name = archiveName;
        if not target or archiving {
            return;
        }
        archiving = True;
        try {
            await (root spawn ArchiveMember(member_id=target));
            forgetWorkspace();
            archiveId = "";
            await loadAll();
            toast.success(name + " archived");
        } except Exception as e {
            toast.error("Could not archive that person");
        }
        archiving = False;
    }
    async def applyRoles(memberId: str, next: list[str], undoable: bool) {
        was: list[str] = [];
        who = "";
        for m in members {
            if m.id == memberId {
                was = m.roles;
                who = m.name;
            }
        }
        try {
            result = await (root spawn SetMemberRoles(member_id=memberId, roles=next));
            forgetWorkspace();
            saved = result.reports[0] if result.reports else None;
            if saved {
                members = [saved if m.id == memberId else m for m in members];
            }
            rResult = await (root spawn ListRoles());
            roles = rResult.reports[0] if rResult.reports else roles;
            if undoable {
                toast.success(
                    "Roles saved for " + who,
                    {
                        "action": {
                            "label": "Undo",
                            "onClick": lambda { applyRoles(memberId, was, False) },
                        },
                    },
                );
            }
        } except Exception as e {
            toast.error("Could not save those roles");
        }
    }
    async def applyProjects(memberId: str, next: list[str], undoable: bool) {
        was: list[str] = [];
        who = "";
        for m in members {
            if m.id == memberId {
                was = m.project_ids;
                who = m.name;
            }
        }
        try {
            for pid in next {
                if pid not in was {
                    await (root spawn AssignToProject(member_id=memberId, project_id=pid));
                }
            }
            for pid in was {
                if pid not in next {
                    await (root spawn UnassignFromProject(member_id=memberId, project_id=pid));
                }
            }
            forgetWorkspace();
            mResult = await (root spawn ListMembers());
            members = mResult.reports[0] if mResult.reports else members;
            if undoable {
                toast.success(
                    "Projects saved for " + who,
                    {
                        "action": {
                            "label": "Undo",
                            "onClick": lambda { applyProjects(memberId, was, False) },
                        },
                    },
                );
            }
        } except Exception as e {
            toast.error("Could not save those projects");
        }
    }
    def setField(key: str, value: str) {
        updated = {**form};
        updated[key] = value;
        form = updated;
    }
    def addRole {
        draft = form["roleDraft"].strip();
        if not draft or draft in mRoles {
            return;
        }
        mRoles = mRoles + [draft];
        setField("roleDraft", "");
    }
    def addTag {
        draft = form["tagDraft"].strip();
        if not draft or draft in mTags {
            return;
        }
        mTags = mTags + [draft];
        setField("tagDraft", "");
    }
    def toggleRoleOption(role: str) {
        if role in mRoles {
            mRoles = [r for r in mRoles if r != role];
        } else {
            mRoles = mRoles + [role];
        }
    }
    def removeRole(role: str) {
        mRoles = [r for r in mRoles if r != role];
    }
    def toggleTag(tag: str) {
        if tag in mTags {
            mTags = [t for t in mTags if t != tag];
        } else {
            mTags = mTags + [tag];
        }
    }
    def toggleProject(projectId: str) {
        if projectId in mProjects {
            mProjects = [p for p in mProjects if p != projectId];
        } else {
            mProjects = mProjects + [projectId];
        }
    }
    def openCreate {
        editingId = "";
        form = BLANK_MEMBER;
        mRoles = [];
        mTags = [];
        mProjects = [];
        dialogOpen = True;
    }
    def openEdit(m: MemberView) {
        editingId = m.id;
        first = m.first_name;
        last = m.last_name;
        if not first and not last {
            bits = m.name.strip().split(" ");
            first = bits[0];
            last = " ".join(bits[1:]);
        }
        form = {
            "first_name": first,
            "last_name": last,
            "email": m.email,
            "github": m.github_username,
            "color": m.color,
            "roleDraft": "",
            "tagDraft": "",
        };
        mRoles = m.roles;
        mTags = m.tags;
        mProjects = m.project_ids;
        dialogOpen = True;
    }
    def askArchive(m: MemberView) {
        archiveId = m.id;
        archiveName = m.name;
    }
    def selectSection(value: str) {
        current = value;
        w: any = window;
        w.scrollTo({"top": 0, "left": 0, "behavior": "instant"});
        if str(w.location.pathname) != "/workspace"
            or ("tab=" + value) not in str(w.location.search)
        {
            blank: dict[str, any] = {};
            w.history.replaceState(blank, "", "/workspace?tab=" + value);
        }
    }

    active = [m for m in members if m.active];
    activeProjects = [p for p in projects if p.active];
    allTags: list[str] = [];
    for m in active {
        for tag in m.tags {
            if tag not in allTags {
                allTags.append(tag);
            }
        }
    }
    roleOptions: list[str] = [];
    for r in roles {
        roleOptions.append(r.name);
    }
    for m in active {
        for held in m.roles {
            if held not in roleOptions {
                roleOptions.append(held);
            }
        }
    }
    memberHandlers: dict[str, any] = {
        "onEdit": openEdit,
        "onArchive": askArchive,
        "onRoles": lambda (memberId: str, next: list[str]) { applyRoles(memberId, next, True) },
        "onProjects": lambda (memberId: str, next: list[str]) {
            launch(applyProjects(memberId, next, True));
        },
        "onManageRoles": lambda { selectSection("roles"); },
        "onManageProjects": lambda { selectSection("projects"); },
    };

    return <div className="w-full">
        <div className="flex flex-col gap-4 md:flex-row md:gap-6">
            <WorkspaceRail items={SECTIONS} current={current} onSelect={selectSection} />
            <div
                key={current}
                className="flex max-w-[920px] min-w-0 flex-1 animate-in flex-col gap-6 duration-150 fade-in motion-reduce:animate-none"
            >
                {
                    if current == "organization" {
                        <OrganizationSection key="organization" />
                    }
                }
                {
                    if current == "people" {
                        <PeopleSection
                            key="people"
                            members={active}
                            projects={activeProjects}
                            roleOptions={roleOptions}
                            showTags={len(allTags) > 0}
                            loading={loading}
                            handlers={memberHandlers}
                            onCreate={openCreate}
                        />
                    }
                }
                {
                    if current == "projects" {
                        <ProjectsSection
                            key="projects"
                            members={active}
                            projects={projects}
                            repos={repos}
                            loading={loading}
                            onChanged={loadAll}
                        />
                    }
                }
                {
                    if current == "roles" {
                        <RolesSection
                            key="roles"
                            members={active}
                            roles={roles}
                            steps={steps}
                            loading={loading}
                            onChanged={loadAll}
                            onPeople={lambda { selectSection("people"); }}
                            responsibilities={aiItems}
                        />
                    }
                }
                {
                    if current == "github" {
                        <GithubSection key="github" syncKey={readRound} onChanged={loadAll} />
                    }
                }
                {
                    if current == "preferences" {
                        <PreferencesSection key="preferences" />
                    }
                }
            </div>
        </div>
        <MemberDialog
            open={dialogOpen}
            editing={bool(editingId)}
            form={form}
            roles={mRoles}
            roleOptions={roleOptions}
            memberTags={mTags}
            allTags={allTags}
            projects={activeProjects}
            selectedProjectIds={mProjects}
            saving={saving}
            onField={setField}
            onAddRole={addRole}
            onAddTag={addTag}
            onToggleRole={toggleRoleOption}
            onRemoveRole={removeRole}
            onToggleTag={toggleTag}
            onToggleProject={toggleProject}
            onOpenChange={lambda (o: bool) { dialogOpen = o; }}
            onSave={saveMember}
        />
        <ConfirmDialog
            open={bool(archiveId)}
            title={"Archive " + archiveName + "?"}
            body="They leave the roster and every open task they are on. Done tasks and log entries keep their name."
            confirmLabel="Archive person"
            busy={archiving}
            onConfirm={archiveMember}
            onOpenChange={lambda (o: bool) {
                if not o {
                    archiveId = "";
                }
            }}
        />
    </div>;
}
