impl rememberPeopleStep(project: str) {
    try {
        localStorage.setItem("flowline-setup-people:" + project, "1");
    } except Exception {
        return;
    }
}

impl peopleStepDone(project: str) -> bool {
    try {
        return localStorage.getItem("flowline-setup-people:" + project) == "1";
    } except Exception {
        return False;
    }
}

impl page -> JsxPage {
    has step: int = 0,
        orgName: str = "",
        savedOrg: str = "",
        projectName: str = "",
        projectId: str = "",
        savedProject: str = "",
        orgError: str = "",
        projectError: str = "",
        mFirst: str = "",
        mLast: str = "",
        mRole: str = "",
        firstError: str = "",
        added: list[MemberView] = [],
        choice: str = "simple",
        saveError: str = "",
        busy: bool = False;

    async can with entry {
        await boot();
    }

    async def boot {
        try {
            profile = await fetchProfile();
            existingOrg = str(profile["org_name"]) if profile["org_name"] else "";
            orgName = existingOrg;
            savedOrg = existingOrg;
            projResult = await (root spawn ListProjects());
            existing = projResult.reports[0] if projResult.reports else [];
            firstId = "";
            if len(existing) > 0 {
                first = existing[0];
                firstId = jid(first);
                projectName = first.name;
                savedProject = first.name;
                projectId = firstId;
            }
            if not existingOrg.strip() or len(existing) == 0 {
                step = 1;
                return;
            }
            flowResult = await (root spawn GetFlowLine(with_counts=False));
            steps = flowResult.reports[0] if flowResult.reports else [];
            if len(steps) > 0 {
                navigate("/board");
                return;
            }
            roster = await (root spawn ListMembers());
            members = roster.reports[0] if roster.reports else [];
            added = members;
            step = 3 if len(members) > 0 or peopleStepDone(firstId) else 2;
        } except Exception as e {
            step = 1;
        }
    }
    async def saveWorkspace(e: any) {
        e.preventDefault();
        if busy {
            return;
        }
        org = orgName.strip();
        project = projectName.strip();
        orgProblem = "" if org else "Enter a team or company name.";
        projectProblem = "" if project else "Name your first project, like Website redesign.";
        orgError = orgProblem;
        projectError = projectProblem;
        if orgProblem or projectProblem {
            doc: any = document;
            target: any = doc.getElementById("setup-org" if orgProblem else "setup-project");
            if target {
                target.focus();
            }
            return;
        }
        saveError = "";
        busy = True;
        try {
            if org != savedOrg {
                ok = await patchProfile({"org_name": org});
                if not ok {
                    saveError = "Could not save the workspace name. Try again.";
                    busy = False;
                    return;
                }
                savedOrg = org;
                w: any = window;
                w.dispatchEvent(
                    new(w.CustomEvent, "flowline:org-renamed", {"detail": {"name": org}})
                );
            }
            if not projectId or project != savedProject {
                result = await (root spawn SaveProject(project_id=projectId, name=project));
                made = result.reports[0] if result.reports else None;
                forgetWorkspace();
                if not made {
                    saveError = "Could not create the project. Try again.";
                    busy = False;
                    return;
                }
                projectId = jid(made);
                savedProject = project;
            }
            step = 2;
        } except Exception as ex {
            saveError = "Could not save that. Try again.";
        }
        busy = False;
    }
    async def addPerson -> bool {
        first = mFirst.strip();
        if not first {
            firstError = "Enter a first name to add someone.";
            doc: any = document;
            target: any = doc.getElementById("setup-first");
            if target {
                target.focus();
            }
            return False;
        }
        role = mRole.strip();
        saveError = "";
        busy = True;
        ok = False;
        try {
            result = await (
                root spawn SaveMember(
                    first_name=first, last_name=mLast.strip(), roles=[role] if role else []
                )
            );
            fresh = result.reports[0] if result.reports else None;
            if fresh {
                if projectId {
                    await (root spawn AssignToProject(member_id=fresh.id, project_id=projectId));
                }
                forgetWorkspace();
                added = added + [fresh];
                mFirst = "";
                mLast = "";
                mRole = "";
                ok = True;
            } else {
                saveError = "Could not add that person. Try again.";
            }
        } except Exception as ex {
            saveError = "Could not add that person. Try again.";
        }
        busy = False;
        if ok {
            doc: any = document;
            target: any = doc.getElementById("setup-first");
            if target {
                target.focus();
            }
        }
        return ok;
    }
    async def submitPerson(e: any) {
        e.preventDefault();
        if busy {
            return;
        }
        await addPerson();
    }
    async def continuePeople {
        if mFirst.strip() {
            ok = await addPerson();
            if not ok {
                return;
            }
        }
        firstError = "";
        saveError = "";
        rememberPeopleStep(projectId);
        step = 3;
    }
    def skipPeople {
        mFirst = "";
        mLast = "";
        mRole = "";
        firstError = "";
        saveError = "";
        rememberPeopleStep(projectId);
        step = 3;
    }
    def personField(field: str, value: str) {
        if field == "first" {
            mFirst = value;
            firstError = "";
        } elif field == "last" {
            mLast = value;
        } else {
            mRole = value;
        }
    }
    def goBack {
        firstError = "";
        saveError = "";
        step = step - 1;
    }
    def drawOwn {
        if not busy {
            navigate("/flowlines?start=blank");
        }
    }
    async def finish {
        if busy {
            return;
        }
        saveError = "";
        busy = True;
        try {
            result = await (root spawn ApplyTemplate(template_key=choice));
            fresh = result.reports[0] if result.reports else [];
            if len(fresh) > 0 {
                forgetWorkspace();
                navigate("/board?new=1");
                return;
            }
            saveError = "That starting point could not be set up. Try again.";
        } except Exception as ex {
            saveError = "Could not set up the board. Try again.";
        }
        busy = False;
    }
    async def submitFinish(e: any) {
        e.preventDefault();
        await finish();
    }
    def pickTemplate(key: str) {
        choice = key;
        saveError = "";
    }
    async def radioKey(e: KeyboardEvent, index: int, keys: list[str]) {
        count = len(keys);
        next = -1;
        if e.key == "ArrowDown" or e.key == "ArrowRight" {
            next = (index + 1) % count;
        } elif e.key == "ArrowUp" or e.key == "ArrowLeft" {
            next = (index - 1 + count) % count;
        } elif e.key == "Home" {
            next = 0;
        } elif e.key == "End" {
            next = count - 1;
        } elif e.key == "Enter" {
            e.preventDefault();
            choice = keys[index];
            await finish();
            return;
        }
        if next >= 0 {
            e.preventDefault();
            choice = keys[next];
            doc: any = document;
            target: any = doc.getElementById("tpl-" + keys[next]);
            if target {
                target.focus();
            }
        }
    }

    return <div className="mx-auto flex w-full max-w-[680px] flex-col gap-8 pt-2 pb-12 sm:pt-6">
        <SetupProgress step={step} />
        {
            if step == 0 {
                <div key="loading" className="flex flex-col gap-5" aria-busy="true">
                    <Skeleton className="h-8 w-72 max-w-full" />
                    <Skeleton className="h-10 w-full" />
                    <Skeleton className="h-10 w-full" />
                </div>
            } elif step == 1 {
                <TeamStep
                    key="team"
                    orgName={orgName}
                    projectName={projectName}
                    orgError={orgError}
                    projectError={projectError}
                    saveError={saveError}
                    busy={busy}
                    onOrg={lambda (v: str) {
                        orgName = v;
                        orgError = "";
                    }}
                    onProject={lambda (v: str) {
                        projectName = v;
                        projectError = "";
                    }}
                    onSubmit={saveWorkspace}
                />
            } elif step == 2 {
                <PeopleStep
                    key="people"
                    project={projectName.strip()}
                    added={added}
                    first={mFirst}
                    last={mLast}
                    role={mRole}
                    firstError={firstError}
                    saveError={saveError}
                    busy={busy}
                    onField={personField}
                    onSubmit={submitPerson}
                    onBack={goBack}
                    onSkip={skipPeople}
                    onContinue={continuePeople}
                />
            } elif step == 3 {
                <FlowStep
                    key="flow"
                    choice={choice}
                    keys={[str(t["key"]) for t in FLOW_LINE_TEMPLATES]}
                    saveError={saveError}
                    busy={busy}
                    onPick={pickTemplate}
                    onKey={radioKey}
                    onSubmit={submitFinish}
                    onBack={goBack}
                    onDraw={drawOwn}
                />
            }
        }
    </div>;
}
