import os;
import time;
import threading;
import logging;
import datetime;
import from stdjac { commit, RemoteError, StoreConflict }
def knob(name: str, fallback: int, floor: int) -> int;

glob INTERVAL_SECONDS: int = knob("FLOWLINE_AI_INTERVAL_SECONDS", 30, 5),
     LEASE_SECONDS: int = knob("FLOWLINE_AI_LEASE_SECONDS", 360, 5),
     BACKOFF_SECONDS: int = knob("FLOWLINE_AI_BACKOFF_SECONDS", 30, 1),
     BACKOFF_STEPS: list[int] = [1, 4, 20],
     RUNS_PER_TICK: int = 2,
     WORKSPACES_PER_TICK: int = 20,
     REVIEWS_AT_ONCE: int = 4,
     TICK_SECONDS: float = 5.0,
     last_tick: float = 0.0,
     asked: dict[str, int] = {},
     answered: list[dict[str, any]] = [],
     answers: threading.Lock = threading.Lock(),
     log: logging.Logger = logging.getLogger("flowline.agents");

def stamp_after(seconds: int) -> str;

def due_runs(holder: Root, now: str) -> list[AgentRun];

def finish(holder: Root, run: AgentRun, status: str, why: str, stamp: str);
def settle_tasks(holder: Root, moved: list[AgentRun], stamp: str);
def has_open(holder: Root) -> bool;
def agent_brief(a: Agent) -> str;
def run_mode(r: any) -> str;
def claim(holder: Root) -> dict[str, any];

def ask(job: dict[str, any]) -> dict[str, any];

def answer(root_jid: str, job: dict[str, any]);
def send_back(holder: Root, run: AgentRun, t: Task, stamp: str);
def apply(holder: Root, results: list[dict[str, any]]);

def settle_answers;
def start_workspace(root_jid: str) -> bool;
def claim_due;

@schedule(interval=5.0)
def run_ai_reviews;
