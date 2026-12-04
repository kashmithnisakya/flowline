# Tenancy and security

One account is one organization, and one organization must never
see another's data. Most of that is guaranteed by how walkers run. The rest is
one rule that every mutation follows by hand.
{ .fl-lede }

## Isolation is structural

Every walker endpoint is declared `walker:prot`, so it requires a signed-in
caller's session token (an untagged walker is not served to a browser at all).
The server finds the caller's root from the token and spawns the walker **on
that root**. A traversal such as
`[root --> ...]` can only reach nodes reachable from there, so a list walker
cannot return another tenant's rows no matter how it filters. There are no
public (`:pub`) walkers.

## Resolution is not authorization

The weak spot is an id in a request body. `jobj(id)` turns a jid into
whatever it names: nothing, an edge, or a node of any type. flowline does not
treat that as permission. **Every jid-addressed mutation checks ownership
explicitly** before touching anything:

```jac title="impl/models.impl.jac"
impl owned(holder: Node, target: Node) -> bool {
    frontier: list[Node] = [target];
    for hop in range(3) {
        higher: list[Node] = [];
        for node_ in frontier {
            for owner in [node_ <--] {
                if jid(owner) == jid(holder) {
                    return True;
                }
                if is_container(owner) {
                    higher.append(owner);
                }
            }
        }
        frontier = higher;
    }
    return False;
}
```

Does this node belong to the caller's root? `owned` climbs container edges, at
most three hops (task, project, Projects box; responsibility, role, Roles
box). Typed in-edges never lead to a container, so they drop out. "My root" is
the tenant line.

Most mutations inherit the check from a **lookup base** that resolves, checks
and only then visits:

```jac title="services/tasks/tasks.jac"
walker find_task {
    has task_id: str = "";

    can locate with Root entry;
}

walker:prot DeleteTask(find_task) {
    can remove with Task entry;
}
```

```jac title="services/tasks/impl/tasks.impl.jac"
impl find_task.locate with Root entry {
    target = resolve(self.task_id);
    if isinstance(target, Task) and owned(here, target) {
        chosen: Task = target;
        visit [chosen];
    }
}
```

`DeleteTask.remove` then runs on the task itself, and never runs at all for an
id the caller does not own.

The same pattern covers `find_project`, `find_member` and `find_step`. A walker that takes a second id (an assignee, a reviewer, a
target project) resolves and checks that one too.

!!! info "A foreign id is a silent no-op"

    An unknown, malformed or foreign id visits nothing, so the walker reports
    nothing (an empty `reports`) with HTTP 200. The response is deliberately the
    same for "does not exist" and "not yours", so ids cannot be probed.

!!! danger "`here` is not always the root"

    Inside a `Task` or `LogDay` entry ability, `here` is the task or day. The
    caller's root is `root`. Passing `here` to `owned` or a box helper there
    silently drops assignee and project links instead of raising.

## Webhooks never touch a tenant graph

GitHub's deliveries arrive with no user attached. The receiver is a route of
its own, not a walker (`github_event` in `services/github/events.jac`): it
checks `X-Hub-Signature-256` against the webhook secret itself and runs for
**no caller**, so there is no workspace root for it to reach. It does not
apply anything:

1. It looks the delivery's installation id up in the `gh_installations` index,
   which only a completed, ownership-proven connection writes.
2. It drops the App's own echoes and unsupported events.
3. It adds the delivery to the shared `gh_deliveries` queue, keyed by
   GitHub's delivery id, so a redelivery is answered `duplicate` and queued
   once.

The workspace applies its own queue later, **in its own session**
(`DrainGithubEvents`, or the start of `SyncGithub`), and only when the index
binds that installation to its root. No walker ever writes a foreign root.
[GitHub sync](github-sync.md) walks through it.

## GitHub credentials

| Concern | How it is handled |
| --- | --- |
| Long-lived secrets | None stored in the graph. A workspace stores an installation id; each request mints a one-hour installation token from the App's private key and caches it in the program's memory only. |
| Forged install callbacks | `StartGithubInstall` stores a one-shot nonce. `CompleteGithubInstall` burns it before any check, requires it to match, and expires it after 15 minutes. |
| Claiming someone else's installation | Installation ids are small integers, so completing a connection exchanges GitHub's OAuth code for the installer's user token and requires that installation to be visible to that user. The user token is then dropped. |
| Repo names in API paths | `valid_full_name` accepts exactly `owner/repo` with alphanumerics and `-_.`, so `..`, `?` or `#` cannot redirect a request. |
| The App's own writes | Closing or reopening an issue as a card crosses Done comes back as a webhook; the receiver drops it by sender login so it is never applied twice. |

## Errors do not leak internals

An **uncaught** walker exception is answered `500` with nothing but
`<walker> failed`: the exception and the calls it passed through are printed
on the server's output and never sent. A page can explain nothing from that,
so anything that can fail outside the app's control is caught inside the
walker, logged server-side with an operator hint, and reported as an empty
result or an `{"ok": false, "error": ...}` dict:

- The assistant catches LLM failures (`_llm_failed`) and reports nothing; the
  client shows "not available right now".
- Every GitHub call goes through `gh_request`, which maps failures to
  `not_connected`, `network`, `rate_limited`, `unauthorized`, `forbidden`,
  `not_found`, `invalid` or `request_failed`, and never passes exception text,
  headers or raw bodies back.

## Verifying isolation

Before merging a change to walkers or `owned()`, run an API gate that signs up
**two** accounts and asserts:

- cross-account reads return nothing;
- foreign-jid `UpdateTask`, `MoveTask`, `DeleteTask`, `AssignToProject`,
  `SaveProject`, `ArchiveMember`, `SaveFilterSet` and
  `DeleteFilterSet` are no-ops, and `SetBoardFilters` stores no foreign set;
- every list filter (`project_id`, `assignee_id`, `step_id`, `task_id`) yields
  nothing for a foreign id, and `RoadmapSnapshot` with a foreign project reads
  empty.

CI's webhook gate additionally checks that three workspaces stay isolated
through the connect, poll and delivery paths. See
[Verification and CI](../contributing/verification.md).
