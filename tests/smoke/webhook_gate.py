#!/usr/bin/env python3
"""Smoke test for the GitHub integration against a running `neojac run flowline`
server whose GITHUB_API_BASE / GITHUB_WEB_BASE point at github_stub.py: the
real connect round trip binds the installation, the poll back-fills the
stub's issues, and signed deliveries to /webhook/GithubEvent are queued by
the receiver and applied by the workspace's drain, with every guard and the
isolation between workspaces asserted. Usage:
webhook_gate.py [base_url] [stub_url]; the webhook secret comes from
GITHUB_APP_WEBHOOK_SECRET and the App slug from GITHUB_APP_SLUG."""
import hashlib
import hmac
import json
import os
import sys
import time
import urllib.error
import urllib.request
import uuid
from datetime import datetime, timedelta, timezone
from pathlib import Path
from urllib.parse import parse_qs, urlparse
import re

BASE = (sys.argv[1] if len(sys.argv) > 1 else "http://localhost:8000").rstrip("/")
STUB = (sys.argv[2] if len(sys.argv) > 2 else "http://127.0.0.1:8099").rstrip("/")
SECRET = os.environ.get("GITHUB_APP_WEBHOOK_SECRET", "ci-webhook-secret")
BOT = os.environ.get("GITHUB_APP_SLUG", "ci-app") + "[bot]"
REPO = "ci-org/ci-repo"
INST_A, INST_B, INST_A2, INST_D, INST_S = 111, 222, 333, 444, 666
# The second workspace nobody opens, for the rotation check: with a cap per
# tick, both it and INST_S must get a pass.
INST_T = 777
# The scheduled sync's interval as the server was booted (the env the CI
# serve job and perf-serve.sh set); the default is the production one.
SYNC_INTERVAL = int(os.environ.get("FLOWLINE_SYNC_INTERVAL_SECONDS") or "300")
# Workspaces one tick takes, as the server was booted. A tick takes the ones
# whose pass is oldest, so with a cap below the number this gate binds, every
# workspace still comes up, a tick later.
SYNC_MAX = int(os.environ.get("FLOWLINE_SYNC_MAX_WORKSPACES") or "20")
# Never connected by any workspace, in this run or an earlier one against the
# same store: the index is a docs-store row and outlives a single gate run.
INST_NONE = 555
READY_TIMEOUT = 600
TOKEN = ""
FAILS: list[str] = []
# The accounts plugin takes 10 registrations from one client address in 15
# minutes, and a gate makes more. The server is started with
# JAC_TRANSPORT_CLIENT_HEADER=x-gate-client, so each account this gate makes
# comes from an address of its own.
CLIENT = "10.0.0.1"


def new_client():
    global CLIENT
    CLIENT = "10." + ".".join(str(b) for b in uuid.uuid4().bytes[:3])


def req(base, method, path, body=None, headers=None, raw=None, auth=True):
    h = {"Accept": "application/json"}
    data = raw
    if body is not None:
        h["Content-Type"] = "application/json"
        data = json.dumps(body).encode()
    if raw is not None:
        h["Content-Type"] = "application/json"
    if auth and TOKEN:
        h["Authorization"] = f"Bearer {TOKEN}"
    h["X-Gate-Client"] = CLIENT
    if headers:
        h.update(headers)
    r = urllib.request.Request(base + path, data=data, method=method, headers=h)
    try:
        with urllib.request.urlopen(r, timeout=90) as resp:
            return resp.status, resp.read()
    except urllib.error.HTTPError as e:
        return e.code, e.read()


def endpoints():
    # Every walker the server declares, by the module that declares it: a
    # walker is served at /__jac/spawn/<space>/<module>/<name>.
    repo, found = Path(__file__).resolve().parents[2], {}
    for path in sorted((repo / "services").rglob("*.jac")):
        if path.name.endswith((".impl.jac", ".test.jac")):
            continue
        module = ".".join(path.relative_to(repo).with_suffix("").parts)
        for name in re.findall(r"^walker(?::\w+)?\s+(\w+)", path.read_text(), re.M):
            found[name] = module
    return found


ENDPOINTS = endpoints()


def spawn(name, body=None):
    """One walker call: its status, its reports and the raw reply. A walker
    that declares its reports' type carries them among its fields; one that
    does not carries them beside the fields."""
    module = ENDPOINTS.get(name, "unknown")
    status, raw = req(BASE, "POST", f"/__jac/spawn/api/{module}/{name}", {"fields": body or {}})
    try:
        data = json.loads(raw).get("data") or {}
    except (ValueError, AttributeError):
        data = {}
    reports = data.get("reports")
    if reports is None and isinstance(data.get("fields"), dict):
        reports = data["fields"].get("reports")
    return status, reports or [], raw


def walker(name, body=None):
    status, reports, raw = spawn(name, body)
    rep = reports[0] if reports else None
    return rep if isinstance(rep, dict) else {"_status": status, "_raw": raw[:300].decode(errors="replace")}


def check(name, ok, detail=""):
    print(("ok   " if ok else "FAIL ") + name + (f"  [{str(detail)[:300]}]" if detail and not ok else ""))
    if not ok:
        FAILS.append(name)
    return ok


def wait_ready():
    deadline = time.time() + READY_TIMEOUT
    while time.time() < deadline:
        try:
            if req(BASE, "GET", "/__jac/auth/", auth=False)[0] == 200:
                return True
        except (urllib.error.URLError, OSError):
            pass
        time.sleep(3)
    return False


def login(label):
    global TOKEN
    tag = uuid.uuid4().hex[:8]
    name, password = f"wh-{label}-{tag}"[:32], f"Ci-{tag}-Xy7!"
    new_client()
    status, raw = req(BASE, "POST", "/__jac/auth/register", {"username": name, "password": password}, auth=False)
    assert status in (200, 201), ("register", status, raw[:200])
    status, raw = req(BASE, "POST", "/__jac/auth/login", {"username": name, "password": password}, auth=False)
    tok = json.loads(raw).get("data", {}).get("token", "") if raw else ""
    assert tok, ("login", status, raw[:200])
    TOKEN = tok
    return TOKEN


def project():
    """Every repo and task needs a project; one per workspace is enough.
    SaveProject reports the raw node, whose id rides as __jid."""
    rep = walker("SaveProject", {"name": "Webhook project"})
    return rep.get("id") or rep.get("__jid") or ""


def connect(installation_id):
    """The real install round trip: nonce from StartGithubInstall, then the
    callback the App would redirect to, answered by the stub."""
    start = walker("StartGithubInstall")
    state = parse_qs(urlparse(start.get("url", "")).query).get("state", [""])[0]
    if not state:
        return start
    return walker("CompleteGithubInstall", {"code": "stub-code", "installation_id": installation_id, "state": state})


def iso(delta_minutes=0):
    return (datetime.now(timezone.utc) + timedelta(minutes=delta_minutes)).strftime("%Y-%m-%dT%H:%M:%SZ")


def sign(body):
    return "sha256=" + hmac.new(SECRET.encode(), body, hashlib.sha256).hexdigest()


def deliver(event, payload, secret=None, delivery=None):
    body = json.dumps(payload).encode()
    sig = sign(body) if secret is None else "sha256=" + hmac.new(secret.encode(), body, hashlib.sha256).hexdigest()
    headers = {"X-Hub-Signature-256": sig, "X-GitHub-Event": event,
               "X-GitHub-Delivery": delivery or str(uuid.uuid4())}
    status, raw = req(BASE, "POST", "/webhook/GithubEvent", headers=headers, raw=body, auth=False)
    rep = {}
    try:
        rep = json.loads(raw)
    except ValueError:
        pass
    return status, rep if isinstance(rep, dict) else {}


def drain():
    return walker("DrainGithubEvents")


def push(event, payload, **kw):
    status, rep = deliver(event, payload, **kw)
    return rep, drain()


def tasks_all():
    rows, page = [], 1
    while True:
        pg = walker("ListTasks", {"scope": "all", "page": page, "page_size": 100})
        rows += pg.get("rows", [])
        if not pg.get("has_more"):
            return rows
        page += 1


def full_task(row):
    # A list row is slim (#227): gh_assignees and pr_review_state ride on GetTask.
    return walker("GetTask", {"task_id": row["id"]}) if row else None


def task_by_issue(number):
    return full_task(next((r for r in tasks_all() if r.get("gh_repo") == REPO and r.get("gh_issue_number") == number), None))


def task_by_title(title):
    return full_task(next((r for r in tasks_all() if r.get("title") == title), None))


def repo_flags(full_name):
    status, reps, raw = spawn("ListRepos")
    rows = reps[0] if reps and isinstance(reps[0], list) else reps
    for r in rows:
        if r.get("full_name") == full_name:
            return (bool(r.get("auto_sync")), bool(r.get("auto_done")))
    return None


def repo_id(full_name):
    status, reps, raw = spawn("ListRepos")
    rows = reps[0] if reps and isinstance(reps[0], list) else reps
    return next((r.get("id", "") for r in rows if r.get("full_name") == full_name), "")


def repo_flag(full_name, key):
    status, reps, raw = spawn("ListRepos")
    rows = reps[0] if reps and isinstance(reps[0], list) else reps
    return next((bool(r.get(key)) for r in rows if r.get("full_name") == full_name), None)


def stub_state():
    status, raw = req(STUB, "GET", "/_stub/state", auth=False)
    return json.loads(raw)


def stub_patches():
    return [c[1] for c in stub_state().get("calls", []) if c[0] == "PATCH"]


def stub_calls(installation_id):
    """The GitHub calls made with this installation's token, in order; the
    state reads themselves and the App-level calls are left out."""
    token = f"stub-install-token-{installation_id}"
    return [(c[0], c[1]) for c in stub_state().get("calls", []) if c[1] != "/_stub/state" and c[2] == token]


def log_rows():
    rows, page = [], 1
    while True:
        pg = walker("ListLogEntries", {"from_date": "2020-01-01", "to_date": "2030-12-31", "page": page, "page_size": 100})
        rows += pg.get("rows", [])
        if not pg.get("has_more"):
            return rows
        page += 1


def issue(number, state, updated, closed=None, title="probe", extra=None):
    item = {
        "number": number, "title": title, "state": state, "body": "", "labels": [], "assignees": [],
        "html_url": f"https://github.com/{REPO}/issues/{number}", "updated_at": updated,
        "closed_at": closed, "created_at": "2026-09-01T00:00:00Z",
        "repository_url": f"https://api.github.com/repos/{REPO}",
    }
    if extra:
        item.update(extra)
    return item


def envelope(action, sender="octocat", inst=INST_A, **kw):
    p = {"action": action, "installation": {"id": inst}, "repository": {"full_name": REPO},
         "sender": {"login": sender, "type": "User"}}
    p.update(kw)
    return p


def main() -> int:
    global TOKEN
    if not check("server ready within timeout", wait_ready()):
        return 2
    status, _ = req(STUB, "POST", "/_stub/reset", {
        "installations": [INST_A, INST_B, INST_A2, INST_D],
        "repos": {REPO: [
            issue(1, "open", "2026-09-02T10:00:00Z", title="Stub issue one"),
            issue(2, "open", "2026-09-02T11:00:00Z", title="Stub issue two"),
            issue(3, "closed", "2026-09-02T12:00:00Z", "2026-09-02T12:00:00Z", title="Stub issue three"),
        ]},
    }, auth=False)
    if not check("github stub reachable", status == 200, str(status)):
        return 2

    # ---------------------------------------------------------- workspace A
    print("== workspace A")
    login("a")
    conn = connect(INST_A)
    check("connect round trip binds the installation", conn.get("ok") and conn.get("connection", {}).get("connected"), conn)
    status_view = walker("GithubStatus")
    check("GithubStatus: connected to the stub account, no deliveries yet",
          status_view.get("connected") and status_view.get("account_login") == "stub-org"
          and not status_view.get("webhook_seen_at"), status_view)
    pid_a = project()
    check("AddRepo without a project attaches nothing", not walker("AddRepo", {"full_name": REPO}).get("id"))
    rid = walker("AddRepo", {"full_name": REPO, "project_id": pid_a}).get("id", "")
    check("AddRepo", bool(rid))
    walker("SetRepoAutoSync", {"repo_id": rid, "enabled": True})
    walker("SetRepoAutoDone", {"repo_id": rid, "enabled": True})
    s = walker("SyncGithub")
    check("poll back-fills the stub's issues", s.get("ok") and s.get("auto_added") == 3 and not s.get("failure"), s)
    check("  and stores the repo's open issue and pull request pages", s.get("lists") == 1, s)
    imports = sorted((r.get("activity"), r.get("item_count"), bool(r.get("task_id")))
                     for r in log_rows() if r.get("activity", "").startswith("Imported"))
    check("  the log gets one line per batch: the two open issues as one, the lone closed one as its own",
          imports == sorted([(f"Imported 2 issues from {REPO}", 2, False), (f"Imported from GitHub {REPO} #3", 0, True)]),
          imports)

    # No walker a page load calls reaches GitHub: the board's snapshot, the
    # workspace read, the GitHub page's lists and the queue drain answer from
    # the graph and the docs store. Only an explicit refresh reads GitHub.
    before = stub_calls(INST_A)
    walker("BoardSnapshot", {"page": 1, "page_size": 500, "with_workspace": True})
    walker("GetWorkspace")
    walker("GithubStatus")
    drain()
    issues = walker("ListRepoIssues", {"repo_id": rid})
    pulls = walker("ListRepoPulls", {"repo_id": rid})
    check("board and GitHub page reads make no GitHub call", stub_calls(INST_A) == before, stub_calls(INST_A)[len(before):])
    check("  the issue list is the page the sync stored", issues.get("ok") and bool(issues.get("synced_at")) and not issues.get("stale")
          and len(issues.get("rows", [])) >= 3 and all(r.get("already_imported") for r in issues.get("rows", [])), issues)
    check("  the pull request list too", pulls.get("ok") and bool(pulls.get("synced_at")) and pulls.get("rows") == [], pulls)
    fresh = walker("ListRepoIssues", {"repo_id": rid, "refresh": True})
    check("  an explicit refresh reads GitHub once and rewrites the page",
          fresh.get("ok") and stub_calls(INST_A) == before + [("GET", f"/repos/{REPO}/issues")] and fresh.get("synced_at", "") >= issues.get("synced_at", ""), (fresh, stub_calls(INST_A)[len(before):]))
    check("  a later page is read live", walker("ListRepoIssues", {"repo_id": rid, "page": 2}).get("ok") and len(stub_calls(INST_A)) == len(before) + 2, stub_calls(INST_A)[len(before):])
    s = walker("SyncGithub", {"auto": True})
    check("an auto pass on cooldown mints no token and makes no GitHub call", s.get("ok") and s.get("pages") == 0 and len(stub_calls(INST_A)) == len(before) + 2, (s, stub_calls(INST_A)[len(before):]))
    t3 = task_by_issue(3) or {}
    check("  closed issue lands on Done", t3.get("status") == "Done" and t3.get("gh_issue_state") == "closed", t3)
    check("  the import keeps GitHub's own dates", t3.get("created_at") == "2026-09-01T00:00:00Z" and t3.get("done_at") == "2026-09-02T12:00:00Z", (t3.get("created_at"), t3.get("done_at")))
    older = walker("ListTasks", {"scope": "older", "page_size": 100}).get("rows", [])
    working = walker("ListTasks", {"scope": "working", "page_size": 100}).get("rows", [])
    check("  an issue closed weeks ago is history, not the working set",
          any(r.get("gh_issue_number") == 3 for r in older) and not any(r.get("gh_issue_number") == 3 for r in working), (len(older), len(working)))
    check("drain on an empty queue", drain().get("drained") == 0)
    N = 1

    status, rep = deliver("ping", {"zen": "Keep it logically awesome.", "hook_id": 1, "hook": {"type": "App"}})
    check("ping answers", status == 200 and rep.get("outcome") == "ping", (status, rep))
    status, rep = deliver("issues", envelope("closed", issue=issue(N, "closed", iso(1), iso(1))), secret="wrong")
    check("wrong secret refused (401)", status == 401, status)
    rep, dr = push("issues", envelope("closed", inst=424242, issue=issue(N, "closed", iso(1), iso(1))))
    check("unknown installation dropped at the receiver", rep.get("outcome") == "unknown_installation" and dr.get("drained") == 0, (rep, dr))

    closed_at, did = iso(1), str(uuid.uuid4())
    status, rep = deliver("issues", envelope("closed", issue=issue(N, "closed", closed_at, closed_at)), delivery=did)
    check("issues.closed is queued", status == 200 and rep.get("outcome") == "queued", (status, rep))
    check("  webhook_seen_at set before any drain", bool(walker("GithubStatus").get("webhook_seen_at")))
    check("  card untouched until the workspace drains", (task_by_issue(N) or {}).get("status") != "Done")
    dr = drain()
    check("  drain applies it and moves the card", dr.get("drained") == 1 and dr.get("applied") == 1 and dr.get("moved") == 1, dr)
    t = task_by_issue(N) or {}
    check("  task Done, state closed", t.get("status") == "Done" and t.get("gh_issue_state") == "closed", t)
    check("  appended after the Done column's last card", t.get("sort_order", 0) > (task_by_issue(3) or {}).get("sort_order", 0),
          (t.get("sort_order"), (task_by_issue(3) or {}).get("sort_order")))
    moved = [r for r in log_rows() if r.get("task_title") == t.get("title") and "issue closed" in r.get("activity", "")]
    check("  one log line dated closed_at", len(moved) == 1 and moved[0].get("at", "")[:16] == closed_at[:16], moved)

    log_mid = len(log_rows())
    rep, dr = push("issues", envelope("closed", issue=issue(N, "closed", closed_at, closed_at)), delivery=did)
    check("duplicate delivery id refused, nothing drained", rep.get("outcome") == "duplicate" and dr.get("drained") == 0 and len(log_rows()) == log_mid, (rep, dr))
    rep, dr = push("issues", envelope("reopened", issue=issue(N, "open", iso(-5))))
    check("stale event drained but not applied", dr.get("drained") == 1 and dr.get("applied") == 0 and (task_by_issue(N) or {}).get("gh_issue_state") == "closed", dr)
    rep, dr = push("issues", envelope("reopened", issue=issue(N, "open", iso(2))))
    t = task_by_issue(N) or {}
    check("newer reopen refreshes state, card stays", dr.get("applied") == 1 and t.get("gh_issue_state") == "open" and t.get("status") == "Done", (dr, t.get("gh_issue_state"), t.get("status")))

    NEW = 999999
    rep, dr = push("issues", envelope("opened", issue=issue(NEW, "open", iso(0), title="Webhook-filed probe")))
    check("issues.opened files a task", dr.get("added") == 1 and task_by_issue(NEW) is not None, dr)
    check("  with its import log line", len([r for r in log_rows() if r.get("task_title") == "Webhook-filed probe"]) == 1)
    p = envelope("opened", issue=issue(999998, "open", iso(0)))
    p["repository"] = {"full_name": "someone/else"}
    rep, dr = push("issues", p)
    check("untracked repo drained without effect", rep.get("outcome") == "queued" and dr.get("applied") == 0 and task_by_issue(999998) is None, (rep, dr))
    rep, dr = push("issues", envelope("closed", sender=BOT, issue=issue(NEW, "closed", iso(3), iso(3))))
    check("the App's own echo dropped at the receiver", rep.get("outcome") == "echo" and dr.get("drained") == 0, (rep, dr))
    rep, dr = push("issue_comment", envelope("created", issue=issue(NEW, "open", iso(3))))
    check("unsupported event not queued", rep.get("outcome") == "unsupported" and dr.get("drained") == 0, (rep, dr))

    pt = walker("CreateTask", {"title": "PR-linked probe", "status": "In Progress", "project_id": pid_a})
    pid = pt.get("id", "")
    check("CreateTask for the PR case", bool(pid), pt)
    walker("UpdateTask", {"task_id": pid, "title": "PR-linked probe", "status": "In Progress", "priority": "Medium",
                          "pr_link": f"https://github.com/{REPO}/pull/50"})
    merged_at = iso(1)
    pr = {"number": 50, "state": "closed", "merged_at": merged_at, "updated_at": merged_at, "draft": False,
          "html_url": f"https://github.com/{REPO}/pull/50", "title": "x"}
    rep, dr = push("pull_request", envelope("closed", pull_request=pr))
    t = task_by_title("PR-linked probe") or {}
    check("pull_request merged moves the linked card", dr.get("moved") == 1 and t.get("status") == "Done" and t.get("pr_state") == "merged", (dr, t.get("status"), t.get("pr_state")))
    pr_rows = [r for r in log_rows() if r.get("task_title") == "PR-linked probe" and "PR merged" in r.get("activity", "")]
    check("  log line dated merged_at", len(pr_rows) == 1 and pr_rows[0].get("at", "")[:16] == merged_at[:16], pr_rows)
    rep, dr = push("pull_request", envelope("reopened", pull_request=dict(pr, state="open", merged_at=None, updated_at=iso(-10))))
    check("stale PR event not applied", dr.get("applied") == 0 and (task_by_title("PR-linked probe") or {}).get("pr_state") == "merged", dr)
    rep, dr = push("pull_request", envelope("closed", pull_request=dict(pr, number=424242)))
    check("unlinked PR drained without effect", dr.get("drained") == 1 and dr.get("applied") == 0, dr)

    # ---------------------------------------------------------- the signals #47 maps: assignee and review
    rt = walker("CreateTask", {"title": "Review probe", "status": "In Progress", "project_id": pid_a})
    rtid = rt.get("id", "")
    walker("UpdateTask", {"task_id": rtid, "title": "Review probe", "status": "In Progress", "priority": "Medium",
                          "pr_link": f"https://github.com/{REPO}/pull/60"})
    rpr = {"number": 60, "state": "open", "merged_at": None, "draft": False,
           "html_url": f"https://github.com/{REPO}/pull/60", "title": "review probe"}

    def review_state():
        return (task_by_title("Review probe") or {}).get("pr_review_state")

    rep, dr = push("pull_request", envelope("review_requested", pull_request=dict(rpr, updated_at=iso(1))))
    check("pull_request.review_requested marks the card as awaiting review", dr.get("applied") == 1 and review_state() == "requested", (dr, review_state()))
    rep, dr = push("pull_request_review", envelope("submitted", pull_request=dict(rpr, updated_at=iso(2)),
                                                  review={"state": "changes_requested", "submitted_at": iso(2), "user": {"login": "octocat"}}))
    check("pull_request_review.submitted records changes_requested", dr.get("applied") == 1 and review_state() == "changes_requested", (dr, review_state()))
    rep, dr = push("pull_request_review", envelope("submitted", pull_request=dict(rpr, updated_at=iso(3)),
                                                  review={"state": "commented", "submitted_at": iso(3), "user": {"login": "octocat"}}))
    check("  a commented review answers nothing and leaves it pending", dr.get("applied") == 0 and review_state() == "changes_requested", (dr, review_state()))
    rep, dr = push("pull_request_review", envelope("submitted", pull_request=dict(rpr, updated_at=iso(4)),
                                                  review={"state": "approved", "submitted_at": iso(4), "user": {"login": "octocat"}}))
    check("  a later approval replaces it", dr.get("applied") == 1 and review_state() == "approved", (dr, review_state()))
    rep, dr = push("pull_request_review", envelope("submitted", pull_request=dict(rpr, updated_at=iso(5)),
                                                  review={"state": "changes_requested", "submitted_at": iso(-10), "user": {"login": "octocat"}}))
    check("  a review that arrives late cannot roll the verdict back", dr.get("applied") == 0 and review_state() == "approved", (dr, review_state()))
    rep, dr = push("pull_request", envelope("review_request_removed", pull_request=dict(rpr, updated_at=iso(6))))
    check("review_request_removed clears it", dr.get("applied") == 1 and review_state() == "", (dr, review_state()))
    rep, dr = push("pull_request_review", envelope("submitted", pull_request=dict(rpr, number=424243, updated_at=iso(7)),
                                                  review={"state": "approved", "submitted_at": iso(7)}))
    check("a review on an unlinked PR drains without effect", dr.get("drained") == 1 and dr.get("applied") == 0, dr)

    A1 = 777201
    rep, dr = push("issues", envelope("opened", issue=issue(A1, "open", iso(1), title="Assignee probe",
                                                            extra={"assignees": [{"login": "Octocat"}]})))
    check("issues carries GitHub's assignees onto the card", dr.get("added") == 1 and (task_by_issue(A1) or {}).get("gh_assignees") == ["octocat"], (dr, (task_by_issue(A1) or {}).get("gh_assignees")))
    rep, dr = push("issues", envelope("assigned", issue=issue(A1, "open", iso(2), title="Assignee probe",
                                                              extra={"assignees": [{"login": "octocat"}, {"login": "hubot"}]})))
    check("issues.assigned adds the second one", dr.get("applied") == 1 and (task_by_issue(A1) or {}).get("gh_assignees") == ["octocat", "hubot"], (dr, (task_by_issue(A1) or {}).get("gh_assignees")))
    rep, dr = push("issues", envelope("unassigned", issue=issue(A1, "open", iso(3), title="Assignee probe", extra={"assignees": []})))
    check("issues.unassigned empties it", dr.get("applied") == 1 and (task_by_issue(A1) or {}).get("gh_assignees") == [], (dr, (task_by_issue(A1) or {}).get("gh_assignees")))

    parent = issue(N, "open", iso(4), extra={"sub_issues_summary": {"total": 1, "completed": 0}})
    child = issue(NEW, "open", iso(4))
    fam = dict(parent_issue=parent, parent_issue_repo={"full_name": REPO}, sub_issue=child, sub_issue_repo={"full_name": REPO})
    rep, dr = push("sub_issues", envelope("sub_issue_added", **fam))
    tp, tc = task_by_issue(N) or {}, task_by_issue(NEW) or {}
    check("sub_issue_added links the family", dr.get("applied") == 1 and tc.get("gh_parent_number") == N and tp.get("gh_sub_total") == 1, (dr, tc.get("gh_parent_number"), tp.get("gh_sub_total")))
    parent["sub_issues_summary"] = {"total": 0, "completed": 0}
    rep, dr = push("sub_issues", envelope("sub_issue_removed", **fam))
    tp, tc = task_by_issue(N) or {}, task_by_issue(NEW) or {}
    check("sub_issue_removed clears it", tc.get("gh_parent_number") == 0 and tp.get("gh_sub_total") == 0, (tc.get("gh_parent_number"), tp.get("gh_sub_total")))
    rep, dr = push("issues", envelope("deleted", issue=issue(NEW, "open", iso(5))))
    check("issues.deleted unlinks the task, keeps the card", dr.get("drained") == 1 and task_by_issue(NEW) is None and task_by_title("Webhook-filed probe") is not None, dr)

    status, rep = deliver("pull_request_review", envelope("submitted", inst=INST_NONE, pull_request=dict(rpr, updated_at=iso(8)),
                                                         review={"state": "approved", "submitted_at": iso(8)}))
    check("a review for an installation no workspace holds is dropped at the receiver", rep.get("outcome") == "unknown_installation", rep)

    status, rep = deliver("issues", envelope("opened", issue=issue(999997, "open", iso(0), title="Sync-drained probe")))
    s = walker("SyncGithub")
    check("SyncGithub drains the queue before polling", s.get("ok") and s.get("drained") == 1 and task_by_title("Sync-drained probe") is not None, s)
    one = [r for r in log_rows() if r.get("task_title") == "Stub issue one" and "issue closed" in r.get("activity", "")]
    check("  the poll adds no duplicate auto-done line", len(one) == 1, len(one))
    status, rep = deliver("issues", envelope("opened", issue=issue(999996, "open", iso(0), title="Auto-pass probe")))
    s = walker("SyncGithub", {"auto": True})
    check("auto pass while live: 15-minute cooldown skips the poll but still drains",
          s.get("ok") and s.get("cooldown_minutes") == 15.0 and s.get("pages") == 0 and s.get("drained") == 1
          and task_by_title("Auto-pass probe") is not None, s)
    s = walker("SyncGithub")
    check("  manual sync ignores the cooldown", s.get("ok") and s.get("pages", 0) >= 1, s)
    token_a = TOKEN

    # ---------------------------------------------------------- workspace B
    print("== workspace B")
    login("b")
    connect(INST_B)
    rid_b = walker("AddRepo", {"full_name": REPO, "project_id": project()}).get("id", "")
    walker("SetRepoAutoSync", {"repo_id": rid_b, "enabled": True})
    rep, dr = push("issues", envelope("opened", inst=INST_B, issue=issue(777001, "open", iso(0), title="B-only probe")))
    check("B drains its own installation's delivery", rep.get("outcome") == "queued" and dr.get("added") == 1 and task_by_title("B-only probe") is not None, (rep, dr))
    status, rep = deliver("issues", envelope("opened", issue=issue(777002, "open", iso(0), title="A-only probe")))
    dr = drain()
    check("A's delivery never drains into B", dr.get("drained") == 0 and task_by_title("A-only probe") is None, dr)
    TOKEN = token_a
    dr = drain()
    check("A drains it; B's task never appears in A", dr.get("added") == 1 and task_by_title("A-only probe") is not None and task_by_title("B-only probe") is None, dr)

    # ---------------------------------------------------------- workspace C takes over A's installation, then leaves
    print("== workspace C")
    login("c")
    connect(INST_A)
    rid_c = walker("AddRepo", {"full_name": REPO, "project_id": project()}).get("id", "")
    walker("SetRepoAutoSync", {"repo_id": rid_c, "enabled": True})
    token_c = TOKEN
    status, rep = deliver("issues", envelope("opened", issue=issue(777003, "open", iso(0), title="Handover probe")))
    TOKEN = token_a
    dr = drain()
    check("the last workspace to connect an installation owns its queue: A drains nothing", dr.get("drained") == 0 and task_by_title("Handover probe") is None, dr)
    TOKEN = token_c
    dr = drain()
    check("  C drains it", dr.get("added") == 1 and task_by_title("Handover probe") is not None, dr)
    walker("DisconnectGithub")
    TOKEN = token_a
    walker("GithubStatus")
    status, rep = deliver("issues", envelope("opened", issue=issue(777004, "open", iso(0), title="Handback probe")))
    dr = drain()
    check("after C disconnects, A's status call reclaims it and drains again", dr.get("added") == 1 and task_by_title("Handback probe") is not None, dr)

    # ---------------------------------------------------------- reconnect with a new installation
    conn = connect(INST_A2)
    check("A reconnects with a new installation", conn.get("ok"), conn)
    status, rep = deliver("issues", envelope("opened", inst=INST_A, issue=issue(777005, "open", iso(0), title="Old install probe")))
    check("  deliveries for the old installation are dropped", rep.get("outcome") == "unknown_installation", rep)
    rep, dr = push("issues", envelope("opened", inst=INST_A2, issue=issue(777006, "open", iso(0), title="New install probe")))
    check("  and the new one flows", dr.get("added") == 1 and task_by_title("New install probe") is not None, (rep, dr))

    # ---------------------------------------------------------- write-back: close the issue on Done
    print("== write-back (A)")
    saved = stub_state()
    rid_a = repo_id(REPO)
    r = walker("SetRepoAutoClose", {"repo_id": rid_a, "enabled": True})
    check("repo opts into close on done", r.get("ok") and bool((r.get("repo") or {}).get("auto_close")), r)
    W1, W2 = 777101, 777102
    rep, dr = push("issues", envelope("opened", inst=INST_A2, issue=issue(W1, "open", iso(0), title="Close-back probe")))
    t = task_by_issue(W1) or {}
    check("a linked open card exists", dr.get("added") == 1 and t.get("gh_issue_state") == "open", (dr, t.get("gh_issue_state")))
    req(STUB, "POST", "/_stub/reset", {"installations": [INST_A, INST_B, INST_A2, INST_D],
                                        "repos": {REPO: [issue(W1, "open", iso(0), title="Close-back probe"),
                                                         issue(W2, "open", iso(0), title="Opt-out probe")]}}, auth=False)
    mv = walker("MoveTask", {"task_id": t.get("id", ""), "status": "Done"})
    patches = stub_patches()
    check("moving it to Done PATCHes the issue closed, once", mv.get("status") == "Done" and patches == [f"/repos/{REPO}/issues/{W1}"], (mv.get("status"), patches))
    st = (stub_state().get("repos", {}).get(REPO, {}) or {}).get(str(W1), {})
    t = task_by_issue(W1) or {}
    check("  the stub's issue is closed and the card knows", st.get("state") == "closed" and t.get("gh_issue_state") == "closed", (st.get("state"), t.get("gh_issue_state")))
    lines = [x for x in log_rows() if x.get("task_title") == "Close-back probe"]
    moves = [x for x in lines if "Moved to Done" in x.get("activity", "")]
    check("  one log line, the move naming the close", len(moves) == 1 and f"closed {REPO} #{W1}" in moves[0].get("activity", ""), [x.get("activity") for x in lines])
    status, rep = deliver("issues", envelope("closed", inst=INST_A2, sender=BOT, issue=issue(W1, "closed", iso(1), closed=iso(1), title="Close-back probe")))
    dr = drain()
    after = [x for x in log_rows() if x.get("task_title") == "Close-back probe"]
    t = task_by_issue(W1) or {}
    check("the App's echo of that close is dropped: no second line, still Done", rep.get("outcome") == "echo" and dr.get("drained") == 0 and len(after) == len(lines) and t.get("status") == "Done", (rep, dr, len(after), len(lines)))
    s = walker("SyncGithub")
    after = [x for x in log_rows() if x.get("task_title") == "Close-back probe"]
    check("the poll sees the same close and adds no line", s.get("ok") and len(after) == len(lines), (s, len(after), len(lines)))
    W1_PATH = f"/repos/{REPO}/issues/{W1}"
    mv = walker("MoveTask", {"task_id": t.get("id", ""), "status": "In Progress"})
    patches = stub_patches()
    check("moving it back out of Done PATCHes the issue open, once", mv.get("status") == "In Progress" and patches == [W1_PATH, W1_PATH], (mv.get("status"), patches))
    st = (stub_state().get("repos", {}).get(REPO, {}) or {}).get(str(W1), {})
    t = task_by_issue(W1) or {}
    check("  the stub's issue is open again and the card knows", st.get("state") == "open" and t.get("gh_issue_state") == "open", (st.get("state"), t.get("gh_issue_state")))
    lines = [x for x in log_rows() if x.get("task_title") == "Close-back probe"]
    backs = [x for x in lines if "Moved to In Progress" in x.get("activity", "")]
    check("  one log line, the move naming the reopen", len(backs) == 1 and f"reopened {REPO} #{W1}" in backs[0].get("activity", ""), [x.get("activity") for x in lines])
    status, rep = deliver("issues", envelope("reopened", inst=INST_A2, sender=BOT, issue=issue(W1, "open", iso(2), title="Close-back probe")))
    dr = drain()
    after = [x for x in log_rows() if x.get("task_title") == "Close-back probe"]
    t = task_by_issue(W1) or {}
    check("the App's echo of that reopen is dropped: no second line, card stays put", rep.get("outcome") == "echo" and dr.get("drained") == 0 and len(after) == len(lines) and t.get("status") == "In Progress", (rep, dr, len(after), t.get("status")))
    s = walker("SyncGithub")
    after = [x for x in log_rows() if x.get("task_title") == "Close-back probe"]
    check("the poll sees the same reopen and adds no line", s.get("ok") and len(after) == len(lines) and (task_by_issue(W1) or {}).get("status") == "In Progress", (s, len(after), len(lines)))
    up = {"task_id": t.get("id", ""), "title": "Close-back probe", "priority": "Medium", "project_id": pid_a}
    walker("UpdateTask", dict(up, status="Done"))
    st = (stub_state().get("repos", {}).get(REPO, {}) or {}).get(str(W1), {})
    check("a dialog save onto Done closes it too", stub_patches() == [W1_PATH] * 3 and st.get("state") == "closed", (stub_patches(), st.get("state")))
    walker("UpdateTask", dict(up, status="In Progress"))
    st = (stub_state().get("repos", {}).get(REPO, {}) or {}).get(str(W1), {})
    t = task_by_issue(W1) or {}
    # The log orders a day's rows by member and id, not time, so count the
    # reopen lines (the move's and this save's) rather than pick the last.
    reopens = [x for x in log_rows() if x.get("task_title") == "Close-back probe" and f"reopened {REPO} #{W1}" in x.get("activity", "")]
    check("  and a dialog save out of Done reopens it, naming it on the line", stub_patches() == [W1_PATH] * 4 and st.get("state") == "open" and t.get("gh_issue_state") == "open" and len(reopens) == 2, (stub_patches(), st.get("state"), [x.get("activity") for x in reopens]))
    walker("UpdateTask", dict(up, status="Backlog"))
    check("  a save that does not cross Done writes nothing", stub_patches() == [W1_PATH] * 4, stub_patches())
    r = walker("SetRepoAutoClose", {"repo_id": rid_a, "enabled": False})
    rep, dr = push("issues", envelope("opened", inst=INST_A2, issue=issue(W2, "open", iso(0), title="Opt-out probe")))
    t2 = task_by_issue(W2) or {}
    mv = walker("MoveTask", {"task_id": t2.get("id", ""), "status": "Done"})
    t2 = task_by_issue(W2) or {}
    check("opted-out repo: Done writes nothing to GitHub", mv.get("status") == "Done" and stub_patches() == [W1_PATH] * 4 and t2.get("gh_issue_state") == "open", (mv.get("status"), stub_patches(), t2.get("gh_issue_state")))
    rep, dr = push("issues", envelope("closed", inst=INST_A2, issue=issue(W2, "closed", iso(4), iso(4), title="Opt-out probe")))
    mv = walker("MoveTask", {"task_id": t2.get("id", ""), "status": "In Progress"})
    t2 = task_by_issue(W2) or {}
    check("  and leaving Done with a closed issue writes nothing either", dr.get("applied") == 1 and mv.get("status") == "In Progress" and stub_patches() == [W1_PATH] * 4 and t2.get("gh_issue_state") == "closed", (dr, mv.get("status"), stub_patches(), t2.get("gh_issue_state")))
    # Hand the stub back exactly as this section found it: the sections
    # below reason about which fixtures a fresh workspace's first poll sees.
    req(STUB, "POST", "/_stub/reset", {
        "installations": saved.get("installations", []),
        "repos": {r: list(items.values()) for r, items in (saved.get("repos") or {}).items()},
    }, auth=False)

    # ---------------------------------------------------------- workspace D never saw a delivery
    print("== workspace D")
    login("d")
    connect(INST_D)
    rid_d = walker("AddRepo", {"full_name": REPO, "project_id": project()}).get("id", "")
    walker("SetRepoAutoSync", {"repo_id": rid_d, "enabled": True})
    s = walker("SyncGithub", {"auto": True})
    check("auto pass with no deliveries: 1-minute cooldown, first pass polls",
          s.get("ok") and s.get("cooldown_minutes") == 1.0 and s.get("pages", 0) >= 1, s)
    s = walker("SyncGithub", {"auto": True})
    check("  second auto pass inside the minute is skipped", s.get("ok") and s.get("pages") == 0 and s.get("cooldown_minutes") == 1.0, s)

    # ---------------------------------------------------------- the App's lifecycle, on D
    print("== installation lifecycle (D)")
    walker("SetRepoAutoDone", {"repo_id": rid_d, "enabled": True})
    walker("SetRepoAutoClose", {"repo_id": rid_d, "enabled": True})
    check("repo starts with auto-sync and auto-done on", repo_flags(REPO) == (True, True) and repo_flag(REPO, "auto_close") is True, repo_flags(REPO))
    rep, dr = push("installation_repositories", envelope("removed", inst=INST_D, repositories_removed=[{"full_name": REPO}, {"full_name": "someone/else"}]))
    check("installation_repositories.removed turns auto-sync and auto-done off", dr.get("applied") == 1 and repo_flags(REPO) == (False, False), (dr, repo_flags(REPO)))
    check("  and close-on-done off with them", repo_flag(REPO, "auto_close") is False, repo_flag(REPO, "auto_close"))
    req(STUB, "POST", "/_stub/reset", {
        "installations": [INST_A, INST_B, INST_A2, INST_D],
        "repos": {REPO: [
            issue(1, "open", "2026-09-02T10:00:00Z", title="Stub issue one"),
            issue(2, "open", "2026-09-02T11:00:00Z", title="Stub issue two"),
            issue(3, "closed", "2026-09-02T12:00:00Z", "2026-09-02T12:00:00Z", title="Stub issue three"),
            issue(4, "open", "2026-09-03T09:00:00Z", title="Stub issue four"),
        ]},
    }, auth=False)
    s = walker("SyncGithub")
    check("  the next sync scans the repo but files nothing", s.get("ok") and s.get("scanned", 0) >= 1 and s.get("auto_added") == 0 and task_by_issue(4) is None, s)
    rep, dr = push("installation", envelope("suspend", inst=INST_D))
    check("installation.suspend marks the connection invalid", dr.get("applied") == 1 and walker("GithubStatus").get("status") == "invalid", (dr, walker("GithubStatus")))
    rep, dr = push("installation", envelope("unsuspend", inst=INST_D))
    check("installation.unsuspend restores it", dr.get("applied") == 1 and walker("GithubStatus").get("status") == "ok", (dr, walker("GithubStatus")))
    rep, dr = push("installation", envelope("deleted", inst=INST_D))
    check("installation.deleted marks the connection invalid", dr.get("applied") == 1 and walker("GithubStatus").get("status") == "invalid", (dr, walker("GithubStatus")))
    status, rep = deliver("issues", envelope("opened", inst=INST_D, issue=issue(777007, "open", iso(0), title="After delete probe")))
    check("  later deliveries for it are dropped at the receiver", rep.get("outcome") == "unknown_installation", rep)
    walker("GithubStatus")
    status, rep = deliver("issues", envelope("opened", inst=INST_D, issue=issue(777008, "open", iso(0), title="After status probe")))
    check("  and the status call does not rebind it", rep.get("outcome") == "unknown_installation" and drain().get("drained") == 0, rep)

    # ---------------------------------------------------------- the schedule syncs a workspace nobody opens
    print("== scheduled sync")
    req(STUB, "POST", "/_stub/reset", {
        "installations": [INST_A, INST_B, INST_A2, INST_D, INST_S, INST_T],
        "repos": {REPO: [issue(1, "open", "2026-09-02T10:00:00Z", title="Stub issue one")]},
    }, auth=False)
    login("s")
    connect(INST_S)
    rid_s = walker("AddRepo", {"full_name": REPO, "project_id": project()}).get("id", "")
    walker("SetRepoAutoSync", {"repo_id": rid_s, "enabled": True})
    status, rep = deliver("issues", envelope("opened", inst=INST_S, issue=issue(888001, "open", iso(0), title="Schedule probe")))
    check("a delivery for a workspace nobody opens is queued", rep.get("outcome") == "queued", rep)
    if SYNC_INTERVAL > 120:
        print(f"skip the scheduled pass: FLOWLINE_SYNC_INTERVAL_SECONDS is {SYNC_INTERVAL}, boot the server with a short one to observe it")
    else:
        # One interval of grace after the connect, then the next tick.
        deadline = time.time() + 2 * SYNC_INTERVAL + 30
        found = None
        while found is None and time.time() < deadline:
            time.sleep(3)
            found = task_by_title("Schedule probe")
        st = walker("GithubStatus")
        check("the scheduled pass drained the delivery and polled, with no board or drain call",
              found is not None and bool(st.get("last_sync_at")) and task_by_issue(1) is not None, (found, st.get("last_sync_at")))
        stored = walker("ListRepoIssues", {"repo_id": rid_s})
        check("  and stored the repo's issue page", bool(stored.get("synced_at")) and len(stored.get("rows", [])) >= 1, stored)

        # #174: a tick takes at most SYNC_MAX workspaces, oldest pass first.
        # A second workspace nobody opens must still get a pass, within the
        # grace interval plus the ticks its turn needs.
        token_s = TOKEN
        login("t")
        connect(INST_T)
        token_t = TOKEN
        rounds = 2 + -(-6 // max(SYNC_MAX, 1))
        deadline = time.time() + rounds * SYNC_INTERVAL + 30
        seen_t = ""
        while not seen_t and time.time() < deadline:
            time.sleep(3)
            seen_t = walker("GithubStatus").get("last_sync_at") or ""
        TOKEN = token_s
        seen_s = walker("GithubStatus").get("last_sync_at") or ""
        TOKEN = token_t
        check(f"  and a tick capped at {SYNC_MAX} starves neither workspace",
              bool(seen_t) and bool(seen_s), (seen_t, seen_s, rounds))

    print("webhook gate: " + ("PASS" if not FAILS else f"FAIL ({len(FAILS)})"))
    return 1 if FAILS else 0


if __name__ == "__main__":
    sys.exit(main())
