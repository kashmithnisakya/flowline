import from "sonner" { toast }

def normalizeRepoInput(raw: str) -> str;

def:pub ProjectsSection(
    members: list[MemberView] = [],
    projects: list[Project] = [],
    repos: list[RepoView] = [],
    loading: bool = False,
    onChanged: Callable[[], any] = None,
) -> JsxElement;
