import os;
import json;
import hmac;
import logging;
import from stdjac { Request, Response }

glob log: logging.Logger = logging.getLogger("flowline.github"),
     MAX_BODY_BYTES: int = 2097152,
     QUEUED_EVENTS: list[str] = [
         "issues",
         "pull_request",
         "pull_request_review",
         "sub_issues",
         "installation",
         "installation_repositories",
     ];

def outcome(kind: str, detail: str = "") -> dict[str, any];
def answer(status: int, said: dict[str, any]) -> Response;
def signed(secret: str, body: bytes, signature: str) -> bool;
def part(payload: dict[str, any], name: str) -> dict[str, any];
def event_kind(event: str, payload: dict[str, any]) -> str;
def receive(event: str, delivery: str, payload: dict[str, any]) -> dict[str, any];

@restspec(method=HTTPMethod.POST, path="/webhook/GithubEvent")
def:pub github_event(asked: Request) -> Response;

walker:prot DrainGithubEvents {
    can drain with Root entry;
}
