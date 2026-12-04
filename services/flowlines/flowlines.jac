def restatus_tasks(holder: Root, step: WorkflowStep);
def flow_pool(holder: Root, project_id: str, done_days: int) -> list[Task];
def landing_step(t: Task, known: list[str], first_of_kind: dict[str, str]) -> str;

glob MAX_COORD: float = 20000.0;

def safe_coord(v: float) -> float;
def transition(
    to: str, label: str, carries: str, trigger: str, github: str, keep: bool
) -> dict[str, str];

@effects(reads=["WorkflowSteps"], writes=[])
def read_flow_line_meta(box: WorkflowSteps) -> dict[str, str];

walker:prot GetFlowLineMeta {
    has reports: list[dict[str, str]] = [];

    can start with Root entry;

    can read with WorkflowSteps entry;
}

walker:prot RenameFlowLine {
    has name: str = "",
        reports: list[dict[str, str]] = [];

    can start with Root entry;

    can rename with WorkflowSteps entry;
}

glob STEP_TITLES: int = 2;
@effects(reads=["WorkflowStep", "Task"], writes=[])
def read_flow_line(
    box: WorkflowSteps, holder: Root, project_id: str, with_counts: bool, done_days: int
) -> list[StepView];

walker:prot GetFlowLine {
    has project_id: str = "",
        with_counts: bool = True,
        done_days: int = 7,
        reports: list[list[StepView]] = [];

    can start with Root entry;

    can gather with WorkflowSteps entry;
}

walker:prot ListStepTasks {
    has step_id: str = "",
        project_id: str = "",
        done_days: int = 7,
        page: int = 1,
        page_size: int = 0,
        reports: list[TaskPage] = [];

    can start with Root entry;

    can gather with WorkflowStep entry;
}

walker:prot ApplyTemplate {
    has template_key: str = "",
        reports: list[list[StepView]] = [];

    can start with Root entry;

    can apply with WorkflowSteps entry;
}

walker find_step {
    has step_id: str = "";

    can locate with Root entry;
}

walker:prot SaveStep {
    has step_id: str = "",
        name: str = "",
        kind: str = "",
        color: str = "",
        owner: str = "",
        blurb: str = "",
        x: float = 0.0,
        y: float = 0.0,
        reports: list[StepView] = [];

    can start with Root entry;

    can update with WorkflowStep entry;

    can create with WorkflowSteps entry;
}

walker:prot MoveStep(find_step) {
    has x: float = 0.0,
        y: float = 0.0,
        reports: list[StepView] = [];

    can move with WorkflowStep entry;
}

walker:prot SetStepRules(find_step) {
    has needs_due_date: bool = False,
        needs_pr: bool = False,
        reports: list[StepView] = [];

    can apply with WorkflowStep entry;
}

walker:prot DeleteStep(find_step) {
    has reports: list[dict[str, any]] = [];

    can remove with WorkflowStep entry;
}

walker:prot DeleteFlowLine {
    has reports: list[dict[str, any]] = [];

    can start with Root entry;

    can wipe with WorkflowSteps entry;
}

walker:prot LinkTransition {
    has from_id: str = "",
        to_id: str = "",
        label: str = "",
        carries: str = "",
        trigger: str = "",
        github_label: str = "",
        reports: list[dict[str, any]] = [];

    can start with Root entry;
    can link with WorkflowStep entry;
}

walker:prot LabelTransition {
    has from_id: str = "",
        to_id: str = "",
        label: str = "",
        carries: str = "",
        trigger: str = "",
        github_label: str = "",
        keep_label: bool = False,
        reports: list[dict[str, any]] = [];

    can start with Root entry;
    can relabel with WorkflowStep entry;
}

walker:prot UnlinkTransition {
    has from_id: str = "",
        to_id: str = "",
        reports: list[dict[str, any]] = [];

    can start with Root entry;
    can unlink with WorkflowStep entry;
}
