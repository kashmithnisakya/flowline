import os;
import time;
import asyncio;
import logging;
import datetime;
import from jaclang { JacRuntime as Jac }
import from jaclang.runtime.exceptions { MissingAnchorError }
import from jaclang.server.shared_store { shared_store }
import from jaclang.server.bridge { BridgeError }
def knob(name: str, fallback: int, floor: int) -> int;

glob INTERVAL_SECONDS: int = knob("FLOWLINE_AI_INTERVAL_SECONDS", 30, 5),
     LEASE_SECONDS: int = knob("FLOWLINE_AI_LEASE_SECONDS", 360, 5),
     BACKOFF_SECONDS: int = knob("FLOWLINE_AI_BACKOFF_SECONDS", 30, 1),
     BACKOFF_STEPS: list[int] = [1, 4, 20],
     RUNS_PER_TICK: int = 2,
     WORKSPACES_PER_TICK: int = 20,
     log: logging.Logger = logging.getLogger("flowline.agents");

def stamp_after(seconds: int) -> str;

def queued_workspaces(limit: int) -> list[str];

def drop_queued(root_jid: str);
def in_workspace(root_jid: str, body: Callable) -> any;
def due_runs(holder: Root, now: str) -> list[AgentRun];

def finish(holder: Root, run: AgentRun, status: str, why: str, stamp: str);
def settle_tasks(holder: Root, moved: list[AgentRun], stamp: str);
def has_open(holder: Root) -> bool;
def agent_brief(a: Agent) -> str;
def run_mode(r: any) -> str;
def claim(holder: Root) -> dict[str, any];

async def ask(job: dict[str, any]) -> dict[str, any];

async def ask_all(jobs: list[dict[str, any]]) -> list[dict[str, any]];
def send_back(holder: Root, run: AgentRun, t: Task, stamp: str);
def apply(holder: Root, results: list[dict[str, any]]);

def run_workspace(root_jid: str);

@schedule(trigger=ScheduleTrigger.STATIC, interval=INTERVAL_SECONDS)
def run_ai_reviews;
