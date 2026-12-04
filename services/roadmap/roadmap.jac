glob ROADMAP_MAX_ROWS: int = 400,
     WORKING_DONE_DAYS: int = 7;

obj RoadmapData {
    has from_date: str,
        to_date: str,
        rows: list[TaskRow],
        starts: list[str],
        ends: list[str],
        unscheduled: int,
        total: int,
        truncated: bool,
        counts: dict[str, int];
}

def line_counts(holder: Root, working: list[Task]) -> dict[str, int];
def task_span(t: Task) -> list[str];

walker:prot RoadmapSnapshot {
    has from_date: str = "",
        to_date: str = "",
        project_id: str = "",
        reports: list[RoadmapData] = [];

    can start with Root entry;

    can gather with Project entry;
    def plan(holder: Root, open: list[Task], only: str, counts: dict[str, int]) -> RoadmapData;
}
