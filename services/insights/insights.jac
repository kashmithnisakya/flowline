glob ACTIVE_STATUSES: list[str] = ["In Progress", "Review", "Changes Requested"],
     STALE_AFTER_DAYS: int = 7,
     ACTIVITY_LINES: int = 200;

obj BlockedItem {
    has task_id: str,
        title: str,
        project: str,
        assignees: str,
        reason: str,
        since: str;
}

obj ReviewItem {
    has task_id: str,
        title: str,
        project: str,
        reviewer: str,
        review_due: str,
        pr_link: str,
        waiting_days: int;
}

obj AgingItem {
    has task_id: str,
        title: str,
        project: str,
        status: str,
        assignees: str,
        idle_days: int;
}

obj OverdueItem {
    has title: str,
        project: str,
        assignees: str,
        due_date: str,
        status: str;
}

obj PersonStat {
    has name: str,
        roles: str,
        tags: str,
        open_tasks: int,
        done_in_period: int,
        log_entries: int,
        blocked: int;
}

obj ProjectStat {
    has name: str,
        total: int,
        done: int,
        active: int,
        blocked: int;
}

obj ActivityLine {
    has date: str,
        who: str,
        what: str,
        task: str,
        project: str;
}

obj Snapshot {
    has generated_at: str,
        period_from: str,
        period_to: str,
        org_members: int,
        active_projects: int,
        open_tasks: int,
        done_in_period: int,
        log_entries_in_period: int,
        blocked: list[BlockedItem],
        review_queue: list[ReviewItem],
        aging: list[AgingItem],
        overdue: list[OverdueItem],
        people: list[PersonStat],
        projects: list[ProjectStat],
        activity: list[ActivityLine];
}

sem Snapshot.log_entries_in_period = "How many log lines the period holds in all.";
sem Snapshot.activity = "The period's newest log lines, at most 200, oldest first.";
def _days_between(earlier: str, later: str) -> int;
def _ordinal(iso: str) -> int;

def _today -> str;
def _reasons_between(
    holder: Root, open: list[Task], since: str, until: str
) -> dict[str, tuple[str, str]];
def _blocked_items(
    open: list[Task], names: TaskNames, reasons: dict[str, tuple[str, str]]
) -> list[BlockedItem];
def _review_items(open: list[Task], names: TaskNames, today: str) -> list[ReviewItem];
def _aging_items(open: list[Task], names: TaskNames, today: str) -> list[AgingItem];
def _overdue_items(open: list[Task], names: TaskNames, today: str) -> list[OverdueItem];
def build_snapshot(holder: Root, from_date: str, to_date: str) -> Snapshot;

obj OverviewData {
    has counts: TaskTotals,
        logs: LogTotals,
        attention: list[TaskRow],
        attention_total: int,
        members: list[MemberView],
        projects: list[Project],
        review_queue: list[ReviewItem],
        aging: list[AgingItem],
        blocked: list[BlockedItem];
}

walker:prot OverviewSnapshot {
    has monday: str = "",
        from_date: str = "",
        attention_size: int = 8,
        reports: list[OverviewData] = [];

    can build with Root entry;
}

walker:prot Digest {
    has from_date: str = "",
        to_date: str = "",
        reports: list[Snapshot] = [];

    can build with Root entry;
}
