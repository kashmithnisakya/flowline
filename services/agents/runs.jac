import json;
import logging;
import from jaclang.server.shared_store { shared_store }

glob AI_QUEUE: str = "ai_queue",
     log: logging.Logger = logging.getLogger("flowline.agents");

def catalogue_name(key: str) -> str;
def unit_key(r: any) -> str;
def pr_of(t: Task) -> list[any];
def note_queued(root_jid: str, stamp: str);
def queue_responsibilities(
    holder: Root, t: Task, step: WorkflowStep, stamp: str, fresh_commit: bool = False
) -> str;
