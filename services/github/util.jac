import os;
import time;
import base64;
import secrets;
import socket;
import requests;
import jwt;
import json;
import logging;
import from urllib.parse { quote }
import from jaclang.server.shared_store { shared_store }

glob log: logging.Logger = logging.getLogger("flowline.github"),
     GITHUB_API: str = os.environ.get("GITHUB_API_BASE") or "https://api.github.com",
     GITHUB_WEB: str = os.environ.get("GITHUB_WEB_BASE") or "https://github.com",
     TOKEN_CACHE: dict[str, dict[str, any]] = {},
     INSTALL_INDEX: str = "gh_installations",
     DELIVERIES: str = "gh_deliveries",
     REPO_LISTS: str = "gh_repo_lists",
     SYNC_LEASE: str = "sync:",
     log: logging.Logger = logging.getLogger("flowline.github");

def app_id -> str;

def app_slug -> str;

def oauth_client -> list[str];
def private_key -> str;
def missing_config -> list[str];

def install_url(state: str) -> str;

def new_state -> str;
def app_jwt -> str;
def installation_token(installation_id: int) -> str;

def forget_installation(installation_id: int);
def bind_installation(installation_id: int, root_jid: str) -> bool;

def unbind_installation(installation_id: int) -> bool;
def release_binding(installation_id: int, root_jid: str) -> bool;
def root_for_installation(installation_id: int) -> str;
def due_installations(limit: int = 0) -> list[dict[str, any]];
def bot_login -> str;
def utc_stamp -> str;

def enqueue_delivery(installation_id: int, delivery_id: str, payload: dict[str, any]) -> str;

def pending_deliveries(installation_id: int, limit: int) -> list[dict[str, any]];

def mark_delivered(delivery_id: str, applied_at: str, outcome: str);
def purge_deliveries(installation_id: int, before: str);

def drop_deliveries(installation_id: int);
def touch_installation(installation_id: int, seen_at: str);

def note_sync_at(installation_id: int);

def installation_seen_at(installation_id: int) -> str;
def lease_owner -> str;

def acquire_sync_lease(root_jid: str, owner: str, ttl_seconds: int) -> bool;

def release_sync_lease(root_jid: str, owner: str);
def list_key(repo_id: str, kind: str, state: str) -> str;

def store_repo_list(
    repo_id: str, kind: str, state: str, items: list[dict[str, any]], has_more: bool, synced_at: str
) -> bool;
def read_repo_list(repo_id: str, kind: str, state: str) -> dict[str, any];
def drop_repo_lists(repo_id: str);
def clock -> float;
def safe_error(status: int, body: any) -> dict[str, any];
def gh_request(
    token: str,
    method: str,
    path: str,
    params: dict[str, any] | None = None,
    payload: dict[str, any] | None = None,
) -> dict[str, any];
def exchange_code(code: str) -> str;
def user_owns_installation(user_token: str, installation_id: int) -> dict[str, any];
def sync_issue_state(holder: Root, t: Task, closed: bool, stamp: str) -> str;
def repo_policy(holder: Root, full_name: str, policy: str) -> bool;
def write_access(holder: Root) -> list[any];
def write_failed(c: any, result: dict[str, any], what: str);
def held_label(held: list[str], name: str) -> str;
def sync_step_labels(holder: Root, t: Task, from_id: str, to_id: str, already: str) -> str;
def shift_label(held: list[str], name: str, on: bool) -> list[str];

glob LABEL_COLORS: dict[str, str] = {
    "sky": "2E6C97",
    "indigo": "5550AC",
    "amber": "A1711A",
    "rose": "A34B83",
    "emerald": "387A51",
    "slate": "6A726E",
};
def ensure_repo_labels(holder: Root, full_name: str) -> int;
