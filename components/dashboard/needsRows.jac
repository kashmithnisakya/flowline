glob:pub DAY_LABELS: list[str] = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
def:pub relDay(iso: str, today: str) -> str;
def:pub sinceDay(iso: str, today: str) -> str;
def:pub plainLine(text: str) -> str;

def:pub plural(n: int, one: str, many: str) -> str;

def:pub countAll(xs: list[int]) -> int;

def:pub splitNames(joined: str) -> list[str];
def:pub stepChip(steps: list[StepView], stepId: str, status: str) -> dict[str, str];
def:pub workRow(
    id: str, title: str, meta: str, names: list[str], time: str, late: bool, status: str
) -> dict[str, any];

def:pub dueRow(t: TaskRow, today: str) -> dict[str, any];
def:pub withBlocked(
    row: dict[str, any], due: str, today: str, info: dict[str, any], since: str
) -> dict[str, any];
def:pub withReview(row: dict[str, any], r: dict[str, any], held: any) -> dict[str, any];

def:pub group(
    key: str, label: str, tone: str, rows: list[dict[str, any]], more: int, what: str
) -> dict[str, any];
