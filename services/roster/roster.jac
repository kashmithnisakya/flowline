def link_roles(m: Member, names: list[str], rbox: Roles);
@effects(reads=["Member", "Project", "Role"], writes=[])
def read_members(box: Members) -> list[MemberView];

walker:prot ListMembers {
    has reports: list[list[MemberView]] = [];
    can start with Root entry;
    can gather with Members entry;
}

walker find_member {
    has member_id: str = "";

    can locate with Root entry;
}

walker:prot SaveMember {
    has member_id: str = "",
        first_name: str = "",
        last_name: str = "",
        roles: list[str] = [],
        email: str = "",
        github_username: str = "",
        tags: list[str] = [],
        color: str = "",
        reports: list[MemberView] = [];

    can start with Root entry;

    can create with Members entry;

    can update with Member entry;
}

walker:prot SetMemberRoles(find_member) {
    has roles: list[str] = [],
        reports: list[MemberView] = [];

    can set_roles with Member entry;
}

walker:prot ArchiveMember(find_member) {
    can archive with Member entry;
}

@effects(reads=["Role"], writes=[])
def read_roles(box: Roles) -> list[RoleView];

walker:prot ListRoles {
    has reports: list[list[RoleView]] = [];

    can start with Root entry;

    can gather with Roles entry;
}

walker:prot SaveRole {
    has name: str = "",
        new_name: str = "",
        blurb: str = "",
        color: str = "",
        touch_blurb: bool = False,
        reports: list[dict[str, any]] = [];

    can start with Root entry;

    can save with Roles entry;
}

walker:prot DeleteRole {
    has name: str = "",
        reports: list[dict[str, any]] = [];

    can start with Root entry;

    can remove with Roles entry;

    def clear_owners(holder: Root, said: str);
}

@effects(reads=["Repo", "Project"], writes=[])
def read_repos(holder: Root) -> list[RepoView];

walker:prot ListRepos {
    has reports: list[list[RepoView]] = [];

    can gather with Root entry;
}

walker:prot AddRepo {
    has full_name: str,
        project_id: str = "",
        reports: list[RepoView] = [];

    can add with Root entry;
}

walker:prot RemoveRepo {
    has repo_id: str;

    can remove with Root entry;
}
