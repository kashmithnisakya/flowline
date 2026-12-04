import os;
import from jaclang { JacRuntime as Jac }
import from jaclang.runtime.exceptions { MissingAnchorError }
def interval_seconds -> int;
def max_workspaces -> int;

glob SYNC_INTERVAL_SECONDS: int = interval_seconds(),
     SYNC_MAX_WORKSPACES: int = max_workspaces();
def drop_dead_binding(installation_id: int, root_jid: str, why: str);
def sync_workspace(root_jid: str, installation_id: int);

@schedule(trigger=ScheduleTrigger.STATIC, interval=SYNC_INTERVAL_SECONDS)
def sync_connected_workspaces;
