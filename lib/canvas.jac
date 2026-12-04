glob:pub NODE_W: float = 190.0,
         NODE_H: float = 78.0,
         CANVAS_W: float = 1760.0,
         CANVAS_H: float = 560.0,
         NODE_TYPES: list[list[str]] = [
             ["prompt", "Prompt", "Ask the model"],
             ["tool", "Tool", "Read, suggest or write"],
             ["condition", "Condition", "Branch on a result"],
             ["approval", "Approval", "A person decides"],
         ];

def:pub nodeTitle(kind: str) -> str;

def:pub findNode(nodes: list[dict[str, any]], id: str) -> dict[str, any];

def:pub roleName(roles: list[RoleView], id: str) -> str;
def:pub nodeText(
    a: AgentView, n: dict[str, any], steps: list[StepView], roles: list[RoleView]
) -> str;
def:pub edgePath(f: dict[str, any], t: dict[str, any]) -> str;

def:pub newNode(kind: str, agent: AgentView, count: int) -> dict[str, any];
def:pub flowProblems(
    a: AgentView, nodes: list[dict[str, any]], edges: list[dict[str, str]], models: list[list[str]]
) -> list[str];

def:pub drawnOf(c: Canvas) -> dict[str, any];
def:pub canvasOf(nodes: list[dict[str, any]], edges: list[dict[str, str]]) -> Canvas;
