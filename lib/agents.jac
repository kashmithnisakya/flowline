def:pub blankAgent(model: str) -> dict[str, any];
def:pub draftOf(a: AgentView) -> dict[str, any];

def:pub toolKind(key: str) -> str;
def:pub covers(access: dict[str, bool], kind: str) -> bool;
def:pub agentOf(agents: list[AgentView], roleId: str) -> bool;
def:pub dutiesFor(roleName: str) -> list[str];

def:pub dutyBy(key: str) -> dict[str, any];
def:pub stepOfKind(steps: list[StepView], kind: str) -> str;
def:pub applyDuties(draft: dict[str, any], steps: list[StepView]) -> dict[str, any];
def:pub withAccess(draft: dict[str, any], kind: str, on: bool) -> dict[str, any];
def:pub seedFor(roleId: str, roleName: str, steps: list[StepView], model: str) -> dict[str, any];

def:pub eventWord(key: str) -> str;

def:pub stepName(steps: list[StepView], sid: str) -> str;
def:pub whenText(event: str, stepIds: list[str], steps: list[StepView]) -> str;

def:pub modelReady(model: str, models: list[list[str]]) -> bool;

def:pub modelLabel(model: str, models: list[list[str]]) -> str;
def:pub statusOf(a: AgentView, models: list[list[str]]) -> list[str];

def:pub nodeId -> str;
def:pub startCanvas(a: AgentView) -> dict[str, any];
