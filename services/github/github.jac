import re;

glob INSTALL_WINDOW_MINUTES: float = 15.0,
     PAGE_SIZE: int = 50,
     IMPORT_CAP: int = 25,
     SYNC_PAGE_BUDGET: int = 5,
     SYNC_SECONDS_BUDGET: float = 8.0,
     AUTO_SYNC_COOLDOWN_MINUTES: float = 1.0,
     LIVE_SYNC_COOLDOWN_MINUTES: float = 15.0,
     LIVE_WINDOW_MINUTES: float = 60.0,
     LIST_CACHE_MINUTES: float = 20.0,
     SYNC_LEASE_SECONDS: int = 240,
     MANUAL_OWNER: str = "manual",
     REVIEW_VERDICTS: list[str] = ["approved", "changes_requested"],
     SUB_ISSUE_CAP: int = 20,
     DRAIN_LIMIT: int = 200,
     CLOSING_REF: str = r"\b(?:close[sd]?|fix(?:e[sd])?|resolve[sd]?)\s*:?\s+(?:([\w.-]+/[\w.-]+))?#(\d+)";

def connection_of(holder: Root) -> any;

def connection_view(c: any) -> GithubConnectionView;
def ensure_bound(holder: Root, c: any);
def token_of(c: any) -> str;

def mark_invalid(c: any, result: dict[str, any]);

def not_connected -> dict[str, any];
@effects(reads=["GithubConnection"], writes=[])
def read_connection(holder: Root) -> GithubConnectionView;

walker:prot GithubStatus {
    has reports: list[GithubConnectionView] = [];

    can look with Root entry;
}

walker:prot StartGithubInstall {
    has reports: list[dict[str, any]] = [];

    can begin with Root entry;
}

walker:prot CompleteGithubInstall {
    has code: str = "",
        installation_id: int = 0,
        state: str = "",
        reports: list[dict[str, any]] = [];

    can finish with Root entry;
}

walker:prot DisconnectGithub {
    has reports: list[dict[str, any]] = [];
    can disconnect with Root entry;
}

walker:prot ListGithubRepos {
    has query: str = "",
        page: int = 1,
        reports: list[dict[str, any]] = [];

    can browse with Root entry;
}

def owned_full_name(holder: Root, repo_id: str) -> str;
def assignee_logins(item: dict[str, any]) -> list[str];

def label_names(item: dict[str, any]) -> list[str];
def linked_issues(holder: Root, full_name: str, items: list[any]) -> dict[int, str];
def linked_pulls(holder: Root, full_name: str, items: list[any]) -> dict[int, str];

def issue_row(item: dict[str, any], linked: dict[int, str], full_name: str) -> GhIssueRow;
def pr_number_from(link: str) -> int;

def repo_from_link(link: str) -> str;
def repo_from_api_url(url: str) -> str;
def pr_state_of(item: dict[str, any]) -> str;
def fetch_repo_page(token: str, full_name: str, kind: str, state: str, page: int) -> dict[str, any];
def trim_issue(item: dict[str, any]) -> dict[str, any];

def trim_pull(item: dict[str, any]) -> dict[str, any];
def issue_rows(holder: Root, full_name: str, raw: list[any]) -> list[GhIssueRow];

def pull_rows(holder: Root, full_name: str, raw: list[any]) -> list[GhPrRow];
def keep_repo_list(repo_id: str, kind: str, state: str, raw: list[any], stamp: str);
def stored_page(
    holder: Root, repo_id: str, full_name: str, kind: str, state: str
) -> dict[str, any];
def live_page(
    holder: Root, c: any, repo_id: str, full_name: str, kind: str, state: str, page: int
) -> dict[str, any];

def empty_page(page: int) -> dict[str, any];

walker:prot ListRepoIssues {
    has repo_id: str = "",
        state: str = "open",
        page: int = 1,
        refresh: bool = False,
        reports: list[dict[str, any]] = [];

    can browse with Root entry;
}

walker:prot ListRepoPulls {
    has repo_id: str = "",
        state: str = "open",
        page: int = 1,
        refresh: bool = False,
        reports: list[dict[str, any]] = [];

    can browse with Root entry;
}

walker:prot SearchRepoItems {
    has repo_id: str = "",
        kind: str = "issues",
        query: str = "",
        state: str = "open",
        page: int = 1,
        reports: list[dict[str, any]] = [];

    can search with Root entry;
}

def first_done_step(holder: Root) -> str;
def auto_done_land(
    holder: Root, t: Task, step_id: str, step_name: str, why: str, stamp: str, peak: float
) -> float;
def entry_landing(holder: Root) -> list[str];
def file_issue_item(
    holder: Root,
    item: dict[str, any],
    full_name: str,
    number: int,
    target_project: Project,
    members: list[Member],
    col: str,
    step: str,
    done_step: str,
    peaks: dict[str, float],
) -> Task;

walker:prot ImportIssues {
    has repo_id: str = "",
        numbers: list[int] = [],
        project_id: str = "",
        status: str = "Backlog",
        step_id: str = "",
        reports: list[dict[str, any]] = [];

    can pull with Root entry;
}

walker:prot CreateIssueFromTask(find_task) {
    has repo_id: str = "",
        reports: list[dict[str, any]] = [];

    can push with Task entry;
}

walker:prot SetRepoAutoSync {
    has repo_id: str = "",
        enabled: bool = False,
        reports: list[dict[str, any]] = [];

    can put with Root entry;
}

walker:prot SetRepoAutoDone {
    has repo_id: str = "",
        enabled: bool = False,
        reports: list[dict[str, any]] = [];

    can put with Root entry;
}

walker:prot SetRepoLabelSync {
    has repo_id: str = "",
        enabled: bool = False,
        reports: list[dict[str, any]] = [];

    can put with Root entry;
}

walker:prot SetRepoAutoClose {
    has repo_id: str = "",
        enabled: bool = False,
        reports: list[dict[str, any]] = [];

    can put with Root entry;
}

obj SyncContext {
    has holder: Root,
        connection: any,
        token: str,
        stamp: str,
        started: float,
        tracked: list[str] = [],
        merge_done: list[str] = [],
        by_name: dict[str, Repo] = {},
        task_by_key: dict[str, Task] = {},
        task_by_pr: dict[str, Task] = {},
        looked_key: dict[str, bool] = {},
        looked_pr: dict[str, bool] = {},
        child_stamped: dict[str, bool] = {},
        landing: list[str] = [],
        done_step: str = "",
        done_name: str = "Done",
        members: list[Member] = [],
        peaks: dict[str, float] = {},
        step_peaks: dict[str, float] = {},
        done_peak: float = -1.0,
        family_calls: int = 0,
        linked: int = 0,
        refreshed: int = 0,
        auto_added: int = 0,
        auto_done_moves: int = 0,
        unfiled: int = 0,
        filed: list[Task] = [];
}

def sync_context(holder: Root, c: any, token: str, stamp: str) -> SyncContext;
def prefetch_issues(ctx: SyncContext, full_name: str, numbers: list[int]);

def prefetch_pulls(ctx: SyncContext, full_name: str, numbers: list[int]);
def issue_task(ctx: SyncContext, full_name: str, number: int) -> list[Task];

def pull_task(ctx: SyncContext, full_name: str, number: int) -> list[Task];
def remember_issue(ctx: SyncContext, key: str, t: Task);
def reseed(t: Task, was_seeded: bool, before: list[str]);
def stamp_updated(t: Task, item: dict[str, any]);

def stamp_pr_updated(t: Task, item: dict[str, any]);
def closed_refs(full_name: str, body: str) -> list[int];
def pr_task(ctx: SyncContext, full_name: str, item: dict[str, any]) -> list[Task];
def added_labels(held: list[str], now: list[str]) -> list[str];
def apply_pr_item(ctx: SyncContext, full_name: str, key: str, item: dict[str, any]);
def apply_issue_item(
    ctx: SyncContext, r: Repo, repo_project: any, key: str, number: int, item: dict[str, any]
) -> bool;
def refresh_family(ctx: SyncContext, full_name: str, key: str, number: int);
def delivery_outcome(kind: str, detail: str = "") -> dict[str, any];
def event_time(item: dict[str, any]) -> str;
def stale(item: dict[str, any], seen: str) -> bool;

def repo_of(repo: dict[str, any], item: dict[str, any]) -> str;

def repo_project_of(ctx: SyncContext, full_name: str) -> any;

def apply_issue(
    ctx: SyncContext, full_name: str, action: str, item: dict[str, any]
) -> dict[str, any];

def apply_pull(
    ctx: SyncContext, full_name: str, action: str, item: dict[str, any]
) -> dict[str, any];
def rereview(ctx: SyncContext, t: Task, key: str, item: dict[str, any]);
def apply_review(
    ctx: SyncContext, full_name: str, review: dict[str, any], item: dict[str, any]
) -> dict[str, any];
def apply_family(
    ctx: SyncContext,
    action: str,
    parent: dict[str, any],
    parent_repo: dict[str, any],
    child: dict[str, any],
    child_repo: dict[str, any],
) -> dict[str, any];
def apply_installation(ctx: SyncContext, action: str) -> dict[str, any];
def apply_repo_access(
    ctx: SyncContext, action: str, removed: list[dict[str, any]]
) -> dict[str, any];

def apply_delivery(ctx: SyncContext, payload: dict[str, any]) -> dict[str, any];
def drain_deliveries(holder: Root, c: any, limit: int) -> dict[str, any];
def refresh_repo_lists(ctx: SyncContext, full_name: str) -> bool;

walker:prot SyncGithub {
    has auto: bool = False,
        page_budget: int = 0,
        full: bool = False,
        reports: list[dict[str, any]] = [];

    can refresh with Root entry;
}

def sync_summary(
    counts: list[int],
    has_more: bool,
    failure: str,
    last_sync_at: str,
    drained: int = 0,
    cooldown: float = 0.0,
    unfiled: int = 0,
) -> dict[str, any];
