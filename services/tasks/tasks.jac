import from jaclang.lib.jaclib { QPred }

def status_for_step(holder: Root, step_id: str) -> str;
def handoff_target(holder: Root, task: Task, step: WorkflowStep) -> list[Member];
def landing_tail(
    holder: Root, t: Task, handed: list[Member], was: str, from_step: str, moved_by: str
) -> str;
def land_on_step(
    holder: Root,
    t: Task,
    step: WorkflowStep,
    why: str,
    stamp: str,
    peaks: dict[str, float],
    moved_by: str,
);
def follow_trigger(
    holder: Root,
    t: Task,
    trigger: str,
    added: list[str],
    why: str,
    stamp: str,
    peaks: dict[str, float],
) -> bool;
def title_rank(title: str, needle: str) -> int;
def needs_attention(t: Task, today: str) -> bool;
def order_attention(rows: list[Task]);

glob PRIORITY_RANK: dict[str, int] = {"High": 0, "Medium": 1, "Low": 2},
     FAR_FUTURE: str = "9999-12-31";
def column_rank(t: Task, rank: dict[str, int], kind_rank: dict[str, int]) -> int;
def column_ranks(holder: Root) -> tuple[list[str], dict[str, int], dict[str, int]];
def sort_tasks(holder: Root, rows: list[Task], field: str, reverse: bool);

walker:prot ListTasks {
    has scope: str = "working",
        q: str = "",
        project_id: str = "",
        assignee_id: str = "",
        category: str = "",
        tag: str = "",
        estimated: str = "",
        priority: str = "",
        column: str = "",
        sort: str = "",
        sort_dir: str = "asc",
        done_days: int = 7,
        page: int = 1,
        page_size: int = 0,
        reports: list[TaskPage] = [];
    can start with Root entry;

    can gather with Project entry;
    def store_page(holder: Root, projects: list[Project]) -> TaskPage | None;
    def history_base(holder: Root, projects: list[Project], cutoff: str) -> HistoryBase | None;
    def store_order -> tuple[str, bool];
    def narrowed -> bool;
    def history_total(holder: Root, projects: list[Project], cutoff: str) -> int;
    def pool_of(holder: Root, projects: list[Project]) -> list[Task];
    def page_of(holder: Root, pool: list[Task], projects: list[Project]) -> TaskPage;
    def scope_size(
        holder: Root, pool: list[Task], projects: list[Project], cutoff: str, today: str
    ) -> int;
    def assigned_to(holder: Root, found: list[Task]) -> list[Task];
}

def week_of(monday: str) -> str;
def task_totals(
    holder: Root, open: list[Task], week_done: list[Task], names: TaskNames, monday: str
) -> TaskTotals;

walker:prot TaskCounts {
    has monday: str = "",
        reports: list[TaskTotals] = [];

    can count with Root entry;
}

walker:prot TaskHistory {
    has project_id: str = "",
        monday: str = "",
        weeks: int = 12,
        reports: list[WeeklyHistory] = [];

    can start with Root entry;

    can gather with Project entry;
    def starts -> list[str];
    def history_of(projects: list[Project], totals: list[int]) -> WeeklyHistory;
}

walker:prot CreateTask {
    has title: str,
        category: str = "",
        tags: list[str] = [],
        estimate: float = 0.0,
        priority: str = "Medium",
        status: str = "Backlog",
        step_id: str = "",
        due_date: str = "",
        start_date: str = "",
        notes: str = "",
        issue_link: str = "",
        assignee_ids: list[str] = [],
        project_id: str = "",
        reports: list[TaskView] = [];
    can start with Root entry;

    can create with Project entry;
}

def link_assignees(holder: Root, t: Task, wanted: list[str]) -> list[str];

walker find_task {
    has task_id: str = "";

    can locate with Root entry;
}

walker:prot UpdateTask(find_task) {
    has title: str = "",
        category: str = "",
        tags: list[str] = [],
        estimate: float = 0.0,
        priority: str = "",
        status: str = "",
        step_id: str = "",
        due_date: str = "",
        start_date: str = "",
        notes: str = "",
        issue_link: str = "",
        pr_link: str = "",
        reviewer_id: str = "",
        review_due: str = "",
        assignee_ids: list[str] = [],
        project_id: str = "",
        reports: list[TaskView] = [];

    can apply with Task entry;
}

walker:prot GetTask(find_task) {
    has reports: list[TaskView] = [];

    can deliver with Task entry;
}

walker:prot ListTaskTitles {
    has done_days: int = 7,
        limit: int = 500,
        reports: list[list[TaskTitle]] = [];

    can gather with Root entry;
}

glob CHECKLIST_MAX: int = 50,
     CHECKLIST_TEXT_MAX: int = 200;
def checklist_rows(t: Task) -> list[dict[str, any]];

walker:prot AddChecklistItem(find_task) {
    has text: str = "",
        reports: list[TaskView] = [];

    can add with Task entry;
}

walker:prot SetChecklistItem(find_task) {
    has item_id: str = "",
        done: str = "",
        text: str = "",
        reports: list[TaskView] = [];

    can put with Task entry;
}

walker:prot RemoveChecklistItem(find_task) {
    has item_id: str = "",
        reports: list[TaskView] = [];

    can remove with Task entry;
}

walker:prot SetMoveInfo(find_task) {
    has reviewer_id: str = "",
        review_due: str = "",
        pr_link: str = "",
        note: str = "",
        reports: list[TaskView] = [];

    can apply with Task entry;
}

walker:prot MoveTask(find_task) {
    has status: str = "",
        step_id: str = "",
        before_id: str = "",
        after_id: str = "",
        reports: list[TaskView] = [];

    can move with Task entry;
    def landing_sort(holder: Root, moving: Task, landing: str) -> float;
    def in_column(t: Task, landing: str) -> bool;

    def column_peak(holder: Root, landing: str) -> list[Task];

    def column_below(holder: Root, landing: str, bound: float) -> list[Task];

    def column_above(holder: Root, landing: str, bound: float) -> list[Task];

    def column_all(holder: Root, landing: str) -> list[Task];
    def others(rows: list[Task], moving: Task) -> list[Task];
}

walker:prot DeleteTask(find_task) {
    can remove with Task entry;
}
