import os;
import time;
import threading;
import from stdjac { commit }

def interval_seconds -> int;
def max_workspaces -> int;

glob SYNC_INTERVAL_SECONDS: int = interval_seconds(),
     SYNC_MAX_WORKSPACES: int = max_workspaces(),
     last_pass: float = 0.0,
     syncing: threading.Thread | None = None;

def drop_dead_binding(installation_id: int, root_jid: str, why: str);
def sync_workspace(root_jid: str, installation_id: int);
def sync_due_workspaces;

@schedule(interval=10.0)
def sync_connected_workspaces;
