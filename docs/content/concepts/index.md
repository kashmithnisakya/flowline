# Architecture

flowline is a multi-tenant work tracker that follows a team's own flow line
and keeps an activity log of every task, written as
one Jac project. A graph-native backend of walkers and a React client compile
from the same source tree, and neojac builds them into one program that
serves both.
{ .fl-lede }

## The account is the organization

Signing up creates an account, the server gives that account its own graph
**root**, and everything the organization owns hangs under that root: projects,
tasks, the roster, roles, the flow line, the log and the GitHub connection.
The organization's name is data like the rest: an `Organization` node under
the root, read by [`GetOrganization`](../api/authentication.md#getorganization)
and written by [`SaveOrganization`](../api/authentication.md#saveorganization).
An account itself keeps no profile.

The people a workspace tracks are **roster members**, not accounts. Members
never sign in; the assistant always writes about them in the third person.

## A request, end to end

```mermaid
sequenceDiagram
    autonumber
    participant C as React page
    participant R as Server
    participant W as Walker (services/)
    participant G as Caller's graph
    C->>R: POST /__jac/spawn/api/services.tasks.tasks/ListTasks {"fields": {scope, page}} + Bearer token
    R->>R: Find the token's session, and the caller's root
    R->>W: Spawn the walker on that root
    W->>G: visit the Projects box, then each Project
    G-->>W: Task nodes
    W->>W: Filter and sort on node fields, hydrate one page
    W-->>R: report TaskPage
    R-->>C: {"ok": true, "data": {"fields": {..., "reports": [TaskPage]}}}
```

Because the walker starts on the caller's own root, a traversal simply cannot
reach another tenant's nodes. Isolation is structural, not a filter someone
could forget. Read [Tenancy and security](security.md) for the one rule that
still has to be followed by hand.

## Server

| Path | Holds |
| --- | --- |
| `models.jac` | Every `node`, `edge` and `obj` archetype, plus the graph helpers (`owned`, the `*_box` get-or-create helpers, the `*_of` readers, the task readers such as `open_tasks` and `done_since`, the tally helpers, `hydrate_rows`). Nothing else. |
| `services/<section>/` | The API, one folder per section: `projects`, `roster`, `tasks`, `board`, `log`, `flowlines`, `roadmap`, `filters`, `workspace`, `insights`, `assistant`, `agents`, `github`. `services/util.jac` holds shared server-only helpers such as `now_iso` and `page_bounds`, and `services/sharedindex.jac` what is kept for no one workspace. |
| `review/` | The AI review engine: it reads a pull request, asks the model and posts the review. |
| `constants.jac` | The vocabularies shared by client dropdowns and server validation: `STATUSES`, `PRIORITIES`, `STEP_KINDS`, `KIND_STATUS`, `FLOW_LINE_TEMPLATES` and friends. |
| `archwire.jac` | The architecture: which modules are the server's space and which the client's, the one app that runs them, and every import between the project's modules, as a wire. |

A module's declarations are in its `.jac` file, its bodies in
`impl/<module>.impl.jac` beside it, and what would have been its comments in
`notes/<module>.md`: the project keeps the rules neojac holds every project to,
and `neojac check` refuses a comment, a docstring or an inline body.

**A walker is served because of its access tag.** `walker:prot` is an endpoint
for a signed-in caller; an untagged walker (the `find_*` lookup bases) is not
served to a browser at all. There is no router list to add a walker to.

!!! danger "Never move an archetype"

    A kept node is typed by its module's name and its own (`models.Task`).
    Moving `node Task` out of `models.jac` is a rename as far as kept data
    goes: the server then stops at start, because the store holds rows whose
    type the program no longer has.
    That is also why the flow line's archetypes are still called
    `WorkflowStep` and `WorkflowSteps`: the feature was renamed, the
    declarations were not.

### Walker patterns

A **box-scoped walker visits; it does not read from the root.** Its root
ability only decides where to go, and the work happens on arrival:

```jac title="services/roster/roster.jac"
walker:prot ListMembers {
    has reports: list[list[MemberView]] = [];
    can start with Root entry;
    can gather with Members entry;
}
```

```jac title="services/roster/impl/roster.impl.jac"
impl ListMembers.start with Root entry {
    visit [here --> [?:Members]] else {
        report [];
    }
}

impl ListMembers.gather with Members entry {
    report read_members(here);
}
```

A read never makes the box: no box, no members. The rows are built in a local
(inside `read_members`) and reported once; a `has` field that gathered them
would send them a second time, since a walker's fields come back with its
reports.

- A read looks its box up and reports an empty result when there is none, so
  a `GET`-style call never writes.
- A write visits `members_box(here)`, which creates the box on first use.
- A jid-addressed walker resolves the id, checks `owned`, then visits the row.
  The lookup bases `find_task`, `find_step`, `find_project` and
  `find_member` do exactly that.
- Only aggregators that page or sort across kinds (`BoardSnapshot`,
  `OverviewSnapshot`, `TaskCounts`, `ListTasks` without a project,
  `SyncGithub`) stay on the root and use the `*_of` readers.

!!! note "An ability's body restates its event"

    The declaration says `can gather with Members entry;` and the annex
    `impl ListMembers.gather with Members entry { ... }`. An `impl` that
    leaves the event out is refused.

### Lists page, and rows go out once

Anything that grows with history takes `page` and `page_size` and reports one
page object (`TaskPage`, `LogPage`, or a GitHub dict) with `rows`, `has_more`
and `total`. Two performance rules shaped every list walker:

- **A walker's fields come back in the response** with its reports. An
  accumulator field would ship every row a second time, so rows are built in
  a local and reported once.
- **Totals come from tallies, not from counting rows.** The readers in
  `models.jac` name the rows a request works over with a predicate inside
  the graph reference (`[p-->[?:Task, status != "Done"]]`): the working set
  (`open_tasks`, `done_since`, `working_tasks`), the window of a chart
  (`done_in_window`), one GitHub page's numbers (`tasks_by_issue`). The
  all-time totals come from tallies kept on every task write
  (`Project.task_total`, `done_total`, `seeded_done_total`,
  `Projects.categories`), and a task carries its `project_id` and
  `assignee_ids` so a list row never hops an edge (`hydrate_rows` reads
  those fields and resolves names from the roster). The history scopes of
  `ListTasks` (`older`, `done`, `all`) are answered by
  `services/tasks/history.jac`: neojac's store has no query language, so the
  scope, the filters and the sort are applied by the program to the tasks
  the scope reaches, and one page is hydrated. Never build a list by calling
  `to_view()` in a loop.
- **A list row carries what lists render.** Every list walker reports
  `TaskRow`: the note's first line (`note_lead`) and the checklist counts
  instead of the notes and the items, and none of the GitHub-only fields.
  `TaskView` is a `TaskRow` plus those, for one task: `GetTask` and every
  task write report it, and the task sheet loads it when it opens.

Every ordering ends in the jid, so a row cannot move between pages from one
request to the next.

## Client

File-based routing under `pages/`, one file per route:

| Path | File | Access |
| --- | --- | --- |
| `/` | `pages/index.jac` | Public landing page |
| `/login` | `pages/login.jac` | Public; `?mode=signup` opens sign-up |
| `/flowlines`, `/board`, `/roadmap`, `/overview`, `/ai`, `/workspace`, `/setup` | `pages/<name>.jac` | Signed in |
| `/github` | `pages/github.jac` | Signed in; the GitHub App's callback and setup URL, rendered as Workspace on its GitHub section |

A sign-in through Google or GitHub comes back to `/__jac/auth/<provider>`, a
page the server itself serves, so the client has no callback route of its own.

- `pages/layout.jac` is path-aware: the app chrome renders only for signed-in,
  non-public paths. At `lg` and up it is a left sidebar: Overview, AI, the
  projects list, Ask, Workspace and the account. Phones get a header and a
  four-tab bar (Overview, Board, Ask, More). A project's Board, Flow line and
  Roadmap are tabs in the header those pages share. The ⌘K palette works everywhere, and Ask docks as a
  column at 1280px and up and a sheet below. `/setup` gets only the mark and
  Sign out.
- **The project is a scope, not a filter.** The board, the flow line and the
  roadmap show one project, the one picked in the sidebar or by the project's
  name at the top of the page. `lib/project.jac` keeps it per browser (`currentProject`,
  `pickProject`) and tells every mounted page through a `flowline:project`
  window event.
- `/workspace` holds everything configured: Organization, People, Projects,
  Roles, GitHub and Preferences (the theme), one section at a time beside a
  rail (`?tab=` names the section shown).
- `/ai` holds everything AI: the switch for AI responsibilities, the workspace's
  runs, each role's responsibilities and what is sent.
- Pages are thin stateful shells. They own state and handlers (bodies in
  `pages/impl/`) and compose presentational components from
  `components/<area>/`.
- `components/ui/` holds the UI primitives (button, dialog, select and the
  rest), ordinary modules of the project.
- `lib/auth.jac` signs in and out through the runtime's session functions;
  `lib/session.jac` reads who is signed in and the organization's name once
  per page load; `lib/workspace.jac` keeps the workspace view for 60 seconds
  so a page does not read the roster again after the board did;
  `lib/run.jac` starts coroutines nothing awaits; `lib/dates.jac` owns every
  calendar rule (what counts as overdue), so the board's rows, the step
  headers and the overview agree.

### Spaces and wires

Where a module runs is said once, in `archwire.jac`: `space api: native` holds
`models`, `services.*` and `review.*`, and `space site: browser` holds
`pages.*`, `components.*` and `lib.*`. A page reaches a walker or a type of
the server's through a wire (`services.tasks.tasks ++> pages.board { ListTasks }`),
and spawning it there is an HTTP call to the app. See
[Jac gotchas](../contributing/jac-gotchas.md#spaces-and-wires).

## The status bridge

Each flow line step has a semantic **kind** behind its user-chosen name, and
about thirty places in the code key behaviour on what a status *means* (Done is
terminal, Blocked needs attention, Review is a handoff). So every task write
sets both `step_id` and the legacy `status` mapped from the step's kind.
Insights, GitHub sync, the assistant and the log keep reading `status` and
never learn what a step is. [Flow lines](flow-lines.md) covers the mapping and
its fallbacks.
