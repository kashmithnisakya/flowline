glob TTL_MS: float = 60000.0,
     CACHE: dict[str, any] = {"view": None, "at": 0.0, "promise": None};
def emptyWorkspace -> dict[str, any];
def shapeOf(view: any) -> dict[str, any];
def:pub rememberWorkspace(view: any);
def:pub cachedProjects -> list[any];
def:pub cachedAiOpen -> int;
def:pub forgetWorkspace;

def fresh -> bool;

async def fetchWorkspace -> dict[str, any];
async def:pub loadWorkspace -> dict[str, any];
