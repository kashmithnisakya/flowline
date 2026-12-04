impl read_projects(box: Projects) -> list[Project] {
    rows = [box --> [?:Project]];
    rows.sort(key=lambda (p: Project) { p.name });
    return rows;
}

impl ListProjects.start with Root entry {
    visit [here --> [?:Projects]] else {
        report [];
    }
}

impl ListProjects.gather with Projects entry {
    report read_projects(here);
}

impl find_project.locate with Root entry {
    target = resolve(self.project_id);
    if isinstance(target, Project) and owned(here, target) {
        chosen: Project = target;
        visit [chosen];
    }
}

impl SaveProject.start with Root entry {
    if not self.name.strip() {
        disengage;
    }
    if self.project_id {
        target = resolve(self.project_id);
        if isinstance(target, Project) and owned(here, target) {
            chosen: Project = target;
            visit [chosen];
        }
    } else {
        visit projects_box(here);
    }
}

impl SaveProject.create with Projects entry {
    fresh = here ++> Project(
        name=self.name.strip(),
        description=self.description,
        created_at=now_iso(),
        tallies_at=now_iso(),
        history_at=now_iso(),
        keys_at=now_iso(),
    );
    on_attached(root, fresh);
    report fresh;
}

impl SaveProject.update with Project entry {
    here.name = self.name.strip();
    here.description = self.description;
    report here;
}

impl ArchiveProject.archive with Project entry {
    here.active = False;
    report {"archived": jid(here)};
    disengage;
}

impl AssignToProject.start with Root entry {
    m = resolve(self.member_id);
    p = resolve(self.project_id);
    if not isinstance(m, Member) or not isinstance(p, Project) {
        disengage;
    }
    if owned(here, m) and owned(here, p) {
        chosen: Member = m;
        visit [chosen];
    }
}

impl AssignToProject.assign with Member entry {
    found = resolve(self.project_id);
    if not isinstance(found, Project) {
        disengage;
    }
    p: Project = found;
    if not [edge here ->:OnProject:-> p] {
        here +>:OnProject():+> p;
    }
    report {"assigned": True};
    disengage;
}

impl UnassignFromProject.start with Root entry {
    m = resolve(self.member_id);
    p = resolve(self.project_id);
    if not isinstance(m, Member) or not isinstance(p, Project) {
        disengage;
    }
    if owned(here, m) and owned(here, p) {
        chosen: Member = m;
        visit [chosen];
    }
}

impl UnassignFromProject.unassign with Member entry {
    found = resolve(self.project_id);
    if not isinstance(found, Project) {
        disengage;
    }
    p: Project = found;
    for e in [edge here ->:OnProject:-> p] {
        del e;
    }
    report {"unassigned": True};
    disengage;
}
