import from stdjac { encode }
def tool_kind(key: str) -> str;

def kept_ids(holder: Root, ids: list[str], steps: bool) -> list[str];
def setup_problem(holder: Root, f: dict[str, any]) -> dict[str, any];
def model_ready(holder: Root, model: str) -> bool;
def oldest_first(a: Agent) -> str;

walker:prot ListAgents {
    has reports: list[list[AgentView]] = [];

    can start with Root entry;

    can read with Agents entry;
}

walker:prot SaveAgent {
    has agent_id: str = "",
        name: str = "",
        role_id: str = "",
        projects: list[str] = [],
        steps: list[str] = [],
        event: str = "",
        tools: list[str] = [],
        access: dict[str, bool] = {},
        mode: str = "suggest",
        duties: list[str] = [],
        prompt: str = "",
        rules: str = "",
        model: str = "";

    can start with Root entry;

    can create with Agents entry;

    can update with Agent entry;

    def apply(holder: Root, a: Agent);
}

walker:prot SetAgentEnabled {
    has agent_id: str = "",
        enabled: bool = False;

    can start with Root entry;

    can flip with Agent entry;
}

def clean_canvas(raw: Canvas) -> Canvas;

walker:prot SaveAgentCanvas {
    has agent_id: str = "",
        canvas: Canvas = Canvas(nodes=[], edges=[]);

    can start with Root entry;

    can save with Agent entry;
}

walker:prot DeleteAgent {
    has agent_id: str = "";

    can start with Root entry;

    can remove with Agent entry;
}
