import json;
import logging;

glob log: logging.Logger = logging.getLogger("flowline.agents");

def catalogue_name(key: str) -> str;
def unit_key(r: any) -> str;
def pr_of(t: Task) -> list[any];
def queue_responsibilities(
    holder: Root, t: Task, step: WorkflowStep, stamp: str, fresh_commit: bool = False
) -> str;
