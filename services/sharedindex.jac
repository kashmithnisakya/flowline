import json;
import time;
import secrets;
import logging;
import from stdjac { jobj, commit, StoreConflict }

glob index_log: logging.Logger = logging.getLogger("flowline.index");

node Installations {}

node Installation {
    has installation_id: int,
        root_jid: str,
        bound_at: str = "",
        webhook_seen_at: str = "",
        synced_at: str = "";
}

node Deliveries {}

node Delivery {
    has delivery_id: str,
        installation_id: int,
        received_at: str,
        payload: str = "{}",
        applied_at: str = "",
        outcome: str = "";
}

node RepoLists {}

node RepoList {
    has key: str,
        repo_id: str,
        kind: str,
        state: str,
        synced_at: str = "",
        has_more: bool = False,
        items: str = "[]";
}

node AiQueue {}

node QueuedWorkspace {
    has root_jid: str,
        queued_at: str = "";
}

node Leases {}

node Lease {
    has key: str,
        owner: str = "",
        until: float = 0.0;
}

def installations_box -> Installations;
def deliveries_box -> Deliveries;
def repo_lists_box -> RepoLists;
def ai_queue_box -> AiQueue;
def leases_box -> Leases;
def workspace_root(root_jid: str) -> Root | None;
def keep_now -> bool;
def gmt_stamp -> str;
def utc_stamp -> str;
def find_installation(installation_id: int) -> Installation | None;
def bind_installation(installation_id: int, root_jid: str) -> bool;
def unbind_installation(installation_id: int) -> bool;
def release_binding(installation_id: int, root_jid: str) -> bool;
def root_for_installation(installation_id: int) -> str;
def due_installations(limit: int = 0) -> list[dict[str, any]];
def touch_installation(installation_id: int, seen_at: str);
def note_sync_at(installation_id: int);
def installation_seen_at(installation_id: int) -> str;
def enqueue_delivery(installation_id: int, delivery_id: str, payload: dict[str, any]) -> str;
def pending_deliveries(installation_id: int, limit: int) -> list[dict[str, any]];
def mark_delivered(delivery_id: str, applied_at: str, outcome: str);
def purge_deliveries(installation_id: int, before: str);
def drop_deliveries(installation_id: int);
def list_key(repo_id: str, kind: str, state: str) -> str;
def store_repo_list(
    repo_id: str, kind: str, state: str, items: list[dict[str, any]], has_more: bool, synced_at: str
) -> bool;
def read_repo_list(repo_id: str, kind: str, state: str) -> dict[str, any];
def drop_repo_lists(repo_id: str);
def note_queued(root_jid: str, stamp: str);
def queued_workspaces(limit: int) -> list[str];
def drop_queued(root_jid: str);
def acquire_lease(key: str, ttl_seconds: int, owner: str) -> bool;
def release_lease(key: str, owner: str);
