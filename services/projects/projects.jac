@effects(reads=["Project"], writes=[])
def read_projects(box: Projects) -> list[Project];

walker:prot ListProjects {
    has reports: list[list[Project]] = [];
    can start with Root entry;
    can gather with Projects entry;
}

walker find_project {
    has project_id: str = "";

    can locate with Root entry;
}

walker:prot SaveProject {
    has project_id: str = "",
        name: str = "",
        description: str = "",
        reports: list[Project] = [];

    can start with Root entry;
    can create with Projects entry;

    can update with Project entry;
}

walker:prot ArchiveProject(find_project) {
    can archive with Project entry;
}

walker:prot AssignToProject {
    has member_id: str,
        project_id: str;

    can start with Root entry;

    can assign with Member entry;
}

walker:prot UnassignFromProject {
    has member_id: str,
        project_id: str;

    can start with Root entry;

    can unassign with Member entry;
}
