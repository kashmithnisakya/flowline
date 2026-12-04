import from "react" { useEffect }
glob POLL_RUNS_MS: int = 5000;

def runName(key: str) -> str;

def anyOpen(list_: list[AgentRunView]) -> bool;

def:pub AgentRuns(
    taskId: str, refreshKey: str = "", onSettled: Callable[[], any] = None
) -> JsxElement;
