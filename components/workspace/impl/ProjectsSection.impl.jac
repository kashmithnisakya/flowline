impl normalizeRepoInput(raw: str) -> str {
    cleaned = raw.strip();
    cleaned = cleaned.replace("https://github.com/", "");
    cleaned = cleaned.replace("http://github.com/", "");
    cleaned = cleaned.replace("git@github.com:", "");
    cleaned = cleaned.replace("www.github.com/", "");
    if cleaned.endswith(".git") {
        cleaned = cleaned[:-4];
    }
    cleaned = cleaned.strip("/");
    parts = [p for p in cleaned.split("/") if p];
    if len(parts) >= 2 {
        return parts[0] + "/" + parts[1];
    }
    return cleaned;
}

impl ProjectsSection(
    members: list[MemberView] = [],
    projects: list[Project] = [],
    repos: list[RepoView] = [],
    loading: bool = False,
    onChanged: Callable[[], any] = None,
) -> JsxElement {
    has dialogOpen: bool = False,
        editingId: str = "",
        fName: str = "",
        fDescription: str = "",
        fRepoDraft: str = "",
        archiveId: str = "",
        archiveName: str = "",
        busy: bool = False,
        saving: bool = False;

    async def refresh {
        forgetWorkspace();
        if onChanged {
            await onChanged();
        }
    }
    async def removeRepo(repoId: str) {
        try {
            await (root spawn RemoveRepo(repo_id=repoId));
            await refresh();
        } except Exception as e {
            toast.error("Could not remove that repository");
        }
    }
    async def saveProject {
        if not fName.strip() {
            return;
        }
        saving = True;
        try {
            result = await (
                root spawn SaveProject(
                    project_id=editingId, name=fName.strip(), description=fDescription
                )
            );
            saved = result.reports[0] if result.reports else None;
            draft = normalizeRepoInput(fRepoDraft);
            if saved and fRepoDraft.strip() {
                if draft {
                    await (root spawn AddRepo(full_name=draft, project_id=jid(saved)));
                } else {
                    toast.error("That did not look like a GitHub repository");
                }
            }
            fRepoDraft = "";
            dialogOpen = False;
            await refresh();
        } except Exception as e {
            toast.error("Could not save that project");
        }
        saving = False;
    }
    async def archiveProject {
        target = archiveId;
        if not target or busy {
            return;
        }
        busy = True;
        try {
            await (root spawn ArchiveProject(project_id=target));
            archiveId = "";
            await refresh();
            toast.success("Project archived");
        } except Exception as e {
            toast.error("Could not archive that project");
        }
        busy = False;
    }
    def openCreate {
        editingId = "";
        fName = "";
        fDescription = "";
        fRepoDraft = "";
        dialogOpen = True;
    }
    def openEdit(p: Project) {
        editingId = jid(p);
        fName = p.name;
        fDescription = p.description;
        fRepoDraft = "";
        dialogOpen = True;
    }
    def askArchive(p: Project) {
        archiveId = jid(p);
        archiveName = p.name;
    }

    active = [p for p in projects if p.active];
    openCounts: dict[str, int] = {};
    for p in projects {
        openCounts[jid(p)] = p.task_total - p.done_total;
    }
    linkedRepos: list[str] = [];
    autoRepos: list[str] = [];
    for r in repos {
        if archiveId and r.project_id == archiveId {
            linkedRepos.append(r.full_name);
            if r.auto_sync {
                autoRepos.append(r.full_name);
            }
        }
    }
    archiveBody = "It leaves the project pickers, so no one can pick it for a new task. Its tasks, "
        "log entries and repositories keep pointing at it.";
    if len(autoRepos) > 0 {
        archiveBody = archiveBody
            + " Import issues is on for "
            + ", ".join(autoRepos)
            + ", so GitHub keeps adding new issues to it until you turn that off.";
    } elif len(linkedRepos) > 0 {
        archiveBody = archiveBody
            + " Issues you import from "
            + ", ".join(linkedRepos)
            + " still land in it.";
    }

    def loadFrame -> JsxElement {
        return <ProjectTable
            projects={[]}
            repos={[]}
            members={[]}
            openCounts={{}}
            countsReady={False}
            onEdit={openEdit}
            onArchive={askArchive}
            placeholder={3}
        />;
    }

    return <SectionPanel
        section="projects"
        title="Projects"
        count={"" if loading else str(len(active))}
        flush={True}
        actions={<Button size="sm" variant="outline" onClick={openCreate}><IconPlus />
                New project
            </Button>}
    >
        <Reveal ready={not loading} frame={loadFrame()}>
            <div key="rows">
                <ProjectTable
                    projects={active}
                    repos={repos}
                    members={members}
                    openCounts={openCounts}
                    countsReady={not loading}
                    onEdit={openEdit}
                    onArchive={askArchive}
                    onCreate={openCreate}
                />
            </div>
        </Reveal>
        <ProjectDialog
            open={dialogOpen}
            editing={bool(editingId)}
            name={fName}
            description={fDescription}
            saving={saving}
            onName={lambda (v: str) { fName = v; }}
            onDescription={lambda (v: str) { fDescription = v; }}
            onOpenChange={lambda (o: bool) { dialogOpen = o; }}
            onSave={saveProject}
            repos={[r for r in repos if editingId and r.project_id == editingId]}
            repoDraft={fRepoDraft}
            onRepoDraft={lambda (v: str) { fRepoDraft = v; }}
            onRemoveRepo={removeRepo}
        />
        <ConfirmDialog
            open={bool(archiveId)}
            title={"Archive " + archiveName + "?"}
            body={archiveBody}
            confirmLabel="Archive project"
            busy={busy}
            onConfirm={archiveProject}
            onOpenChange={lambda (o: bool) {
                if not o {
                    archiveId = "";
                }
            }}
        />
    </SectionPanel>;
}
