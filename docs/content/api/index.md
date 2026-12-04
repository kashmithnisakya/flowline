# API overview

Every server feature is a Jac **walker**, and the server answers each one at an
HTTP endpoint of its own. There are {{ walker_count }} of them. This section
documents each: its request fields (generated from the source), what it
reports, and how it behaves on bad input.
{ .fl-lede }

## Calling a walker

Every walker is `POST /__jac/spawn/api/<module>/<Name>`, where `<module>` is
the dotted name of the module that declares it (`services.tasks.tasks`); each
walker's block in this reference shows its full path. The body is a JSON
object `{"fields": {...}}` whose keys are the walker's fields, sent with a
Bearer token from [`/__jac/auth/login`](authentication.md). Omitted fields take
their defaults; a field the walker does not have, or a value of the wrong
type, is refused.

=== "curl"

    ```bash
    curl -X POST http://127.0.0.1:8000/__jac/spawn/api/services.tasks.tasks/ListTasks \
      -H "Authorization: Bearer $TOKEN" \
      -H "Content-Type: application/json" \
      -d '{"fields": {"scope": "working", "page": 1, "page_size": 50}}'
    ```

=== "JavaScript"

    ```js
    const res = await fetch("/__jac/spawn/api/services.tasks.tasks/ListTasks", {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${token}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({ fields: { scope: "working", page: 1, page_size: 50 } }),
    });
    const { data } = await res.json();
    const reports = (data.fields && data.fields.reports) || data.reports || [];
    const page = reports[0]; // a TaskPage
    ```

=== "Python"

    ```python
    import requests

    res = requests.post(
        "http://127.0.0.1:8000/__jac/spawn/api/services.tasks.tasks/ListTasks",
        headers={"Authorization": f"Bearer {token}"},
        json={"fields": {"scope": "working", "page": 1, "page_size": 50}},
        timeout=30,
    )
    data = res.json()["data"]
    reports = data["fields"].get("reports") or data.get("reports") or []
    page = reports[0]  # a TaskPage
    ```

=== "Jac (inside the app)"

    ```jac
    result = await (root spawn ListTasks(scope="working", page=1, page_size=50));
    page = result.reports[0] if result.reports else None;
    ```

    A page reaches the walker through its wire in `archwire.jac`
    (`services.tasks.tasks ++> pages.board { ListTasks }`) and spawns it; the
    runtime makes the HTTP call and gives the walker back as the walk left
    it. In the browser the spawn is awaited and needs its own parentheses.

The examples on the other pages write `$BASE` for the server's address and
`$API` for `$BASE/__jac/spawn/api`.

## The response envelope

```json
{
  "ok": true,
  "data": {
    "fields": {
      "scope": "working",
      "page": 1,
      "page_size": 50,
      "reports": [
        { "rows": [], "page": 1, "page_size": 50, "has_more": false, "total": 0, "older": 0 }
      ]
    }
  }
}
```

A spawn answers with the walker as the walk left it: its fields (every one,
not only the three shown) and its reports. **Read the reports.** They hold
whatever the walker `report`ed, in order, and sit in one of two places:

| The walker | Its reports are at |
| --- | --- |
| Declares their type (`has reports: list[T] = [];`), as the walkers that report a typed view or page do (`ListTasks`, `GetWorkspace`) | `data.fields.reports` |
| Declares none, as the walkers that report a plain dict do (`DeleteTask`, `SyncGithub`) | `data.reports`, beside `data.fields` |

A client that reads `data.fields.reports` and falls back to `data.reports`, as
the examples above do, is right for both. Every page in this reference says
what the reports are:

| The reference says | The reports look like |
| --- | --- |
| Reports one `TaskView` | `[ {...} ]` |
| Reports one `list[MemberView]` | `[ [ {...}, {...} ] ]`, the whole list as the first report |
| Reports one dict | `[ {"ok": true, ...} ]` |
| Reports nothing | `[]` |

Do not rely on a walker's other fields in the answer: they are its request
fields echoed back, and its working state.

## Nothing reported means "no-op"

Walkers do not answer bad ids with an error. An empty, malformed, unknown or
**foreign** id visits nothing, and the call returns HTTP 200 with
empty reports. The same happens when validation refuses a write, such as a
blank title. This is deliberate: "does not exist" and "belongs to someone else"
look identical. See [Tenancy and security](../concepts/security.md#resolution-is-not-authorization).

Walkers that talk to something outside the app (GitHub, the flow line editor's
guard rails) report a result dict instead, so the client can explain:

```json
{ "ok": false, "error": "last_of_kind", "message": "This is the only done step. Give another step that kind first, then delete this one." }
```

## Errors

| Status | `kind` | When |
| --- | --- | --- |
| `200` with empty reports | | A no-op: bad or foreign id, refused validation |
| `200` with a report of `{"ok": false, ...}` | | A handled failure (GitHub unreachable, flow line guard) |
| `400` | `rejected` | The body is not JSON, or does not fit the walker's fields: an unknown field, a missing one that has no default, or a value of the wrong type (a string for an `int` field). Nothing is coerced. |
| `401` | `rejected` | Missing, unknown or expired token |
| `404` | `failed` | No such endpoint: a wrong module or walker name, or a walker with no access tag |
| `409` | `conflict` | Other instances of the app changed the same data first, each of the times the call was run |
| `500` | `failed` | An uncaught exception. The reply says only `<walker> failed`; the exception is printed on the server's output. |

Every reply that is not a success is `{"ok": false, "kind": ..., "detail": ...}`,
where `detail` says what was wrong: which field did not fit, or that no one is
signed in.

## Conventions

Ids
:   Every row id is a jid string; treat it as opaque. View objects carry it as
    `id`, and walkers take it as `task_id`, `project_id`, `member_id` and so on.
    Raw nodes (`Project`, `LogEntry`) have no `id` field: their jid is the
    `__jid` key the server adds to a node it sends.

Wire form
:   A reported object is its fields and nothing else; a reported node is its
    fields plus `__jid`. `None` is `null`, and a dict with string keys is an
    object.

Dates
:   Plain ISO strings. Days are `YYYY-MM-DD`; timestamps are UTC with a `Z`
    suffix (`2026-09-15T08:12:33.123456Z`). Due dates and ranges are compared
    as strings.

Paging
:   List walkers that grow with history take a 1-based `page` and a
    `page_size`, where `0` asks for the walker's default and larger values are
    clamped to its cap. They report one page object with `rows`, `has_more`
    and `total` (the count of every matching row, not just the page). Every
    ordering ends in the jid, so a row never moves between pages across two
    requests. Roster-sized lists (members, projects, roles, repos, steps) are
    reported whole.

Statuses
:   `Backlog`, `In Progress`, `Review`, `Changes Requested`, `Done`, `Blocked`.
    Priorities are `High`, `Medium`, `Low`. See [Flow lines](../concepts/flow-lines.md)
    for how steps map onto statuses.

Webhooks
:   GitHub's deliveries go to `/webhook/GithubEvent`, a route of its own, and
    are authenticated by GitHub's signature instead of a token. See
    [Webhooks](webhooks.md).

## Every endpoint

::: endpoints
