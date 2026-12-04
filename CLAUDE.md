# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

`AGENTS.md` covers the neojac CLI basics (`neojac docs`, `neojac check`,
`neojac browse`). This file covers what is specific to *this* app. **Read
`neojac docs <page>` before writing `.jac`**: the syntax looks like Python/JSX
but is neither, and neojac is a clean break from jaclang (the release the app
was written for until December 2026).

## Commands

```bash
neojac install                      # the PyPI and npm packages jac.toml lists
neojac check flowline               # check the whole app: the server space and the site
neojac fmt --fix .                  # format and apply the fixes; CI runs `neojac fmt --check .`
neojac run flowline                 # build and serve at 127.0.0.1:8000 (data in .jac/data/flowline)
neojac dev flowline                 # the same, rebuilding and restarting as you edit
neojac build flowline               # dist/flowline-<os>-<arch>/{flowline,lib,pages}
JAC_FLOWLINE_LISTEN=127.0.0.1:8000 JAC_FLOWLINE_DATA=$PWD/.gate-data \
    dist/flowline-*/flowline        # serve the built program: the pages and the API on one origin
neojac build flowline --place deploy/postgres   # the same program on Postgres (see deploy/postgres)
neojac docs <page> | neojac docs search <text>  # the manual, and what defines a word or a diagnostic
```

Verification is a **hand-written gate suite** (`tests/smoke/`: four API gates
and a Playwright browser gate) plus **browser QA** (see Verification below).

### Running with credentials

Nothing reads `.env` for the server: it reads the process environment, so
export the file first.

```bash
set -a; . ./.env; set +a
neojac build flowline && JAC_FLOWLINE_LISTEN=127.0.0.1:8000 dist/flowline-*/flowline
```

`.env` (gitignored) holds the GitHub App's settings, `FLOWLINE_SECRETS_KEY`
and the rest of what `.env.example` lists. The address is
`JAC_FLOWLINE_LISTEN` (default `127.0.0.1:8000`) and the data directory
`JAC_FLOWLINE_DATA`; a Postgres build reads `DATABASE_URL`.

### Server hygiene: do this before every restart

One program serves everything, so a restart is: stop the old process, start
the new one, and read the startup line for the address. A build does not
restart a running program, and a program left running keeps its port:

```bash
lsof -ti tcp:8000 -sTCP:LISTEN | xargs kill 2>/dev/null
```

## What the move to neojac changed

The sections below this one were written while the app ran on jaclang. What
they say about the product and its data (the flow line, the board, tallies,
tenant isolation, GitHub sync, the design system) still holds. What they say
about the runtime is replaced by this list wherever the two disagree:

- **Layout.** `archwire.jac` holds every import between the project's own
  modules as a wire (`provider ++> consumer { names }`) and the two spaces:
  `api` (native: `models`, `services.*`, `review.*`) and `site` (browser:
  `main`, `pages.*`, `components.*`, `lib.*`), joined by `app flowline`. A
  source has no `import` of a project module, no comment and no docstring:
  every body sits in `impl/<module>.impl.jac` and every explanation in
  `notes/<module>.md` beside it (`[fmt] notes = true`). There are no
  placement pins and no `main.jac` import list; `main.jac` is the site's
  entry only. Never set `human_mode` or `kind = "fixtures"` in `jac.toml`.
- **Endpoints.** A walker tagged `:prot` (jaclang's `:protect`) is served at
  `POST /__jac/spawn/api/<dotted.module>/<Walker>` with `{"fields": {...}}`
  and answers `{"ok": true, "data": {"fields": {...}, "reports": [...]}}`;
  the reports are at `data.fields.reports` when the walker declares a
  `reports` field, else at `data.reports`. A walker whose reports are
  undeclared reports JSON values only, so views inside its replies are
  encoded. Accounts are `/__jac/auth/register`, `/__jac/auth/login` and
  `/__jac/auth/me`; there is no `/walker/` and no `/user/me`.
- **Accounts and the organization.** Sign-up registers a generated user name
  (`usernameFor` in `lib/auth`: a user name is never an email address) with
  the person's email and password, and people sign in with the email. The
  account service keeps no profile and names an account by its user name, so
  the email in the chrome is this browser's remembered copy. The
  organization's name is an `Organization` node (`GetOrganization`,
  `SaveOrganization`); `lib/session` still hands pages the old profile shape.
  Google and GitHub sign-in are the account service's own: it offers
  GitHub where the server runs with `SSO_GITHUB_CLIENT_ID` and
  `SSO_GITHUB_CLIENT_SECRET`, and Google with `SSO_GOOGLE_CLIENT_ID`,
  `SSO_GOOGLE_CLIENT_SECRET` and `JAC_AUTH_ORIGIN`; the callback is
  `<origin>/__jac/auth/<github|google>`, and there is no `/auth/callback`
  page. `components/auth/SsoButtons` draws a button for each way offered.
  An account made that way is its own account, never joined to an email
  one with the same address.
- **No effects table and no runtime walker cache.** Nothing caches a walker
  call for the browser, so `@effects`, `endpointEffects` and the stand-in
  module are gone. `lib/workspace.jac`'s own 60 s cache remains, and the rule
  that a roster write calls `forgetWorkspace()` before its refetch stands.
- **Queries.** The store has no query language: a graph reference loads what
  it names and filters in memory. Task history (`services/tasks/history`)
  filters in memory; the tallies still answer the totals.
- **The shared document store** (`gh_installations`, `gh_deliveries`,
  `gh_repo_lists`, `ai_queue`, the leases) is nodes under `root.shared`
  (`services/sharedindex`).
- **The webhook** is a `@restspec` route that checks GitHub's signature
  itself (`services/github/events`).
- **Background work** (the GitHub sync, the AI runner) is `@schedule`
  functions. A scheduled function runs on the thread that accepts requests,
  so a tick only claims or writes and hands waiting work (GitHub, a model)
  to a thread of its own. One process: there are no worker counts.
- **The review engine** asks a workspace's own model through `review/model`,
  since `by llm()` speaks to one model per deployment (the place names it:
  `llm = "anthropic"` in `deploy/postgres/jac.toml`).
- **`/metrics`** is served by the server behind basic auth with
  `GRAFANA_ADMIN_PASSWORD`, and is not found while that is unset.
- **Pages** are flat under `pages/` (no route groups); `pages/layout.jac`
  guards the signed-in ones.
- **Deploys.** `deploy/postgres` is a neojac place that provides `pgstore`
  for the graph's store in the schema `flowline`. The Kubernetes sizing in
  "Deploy sizing" below describes the jaclang deployment and has not been
  carried over.

### Client rules that differ from React habits (and from jaclang)

- **State read after a write in the same handler is the value last shown.**
  This includes a callee and anything after an `await` in the same handler.
  Pass what was just chosen as an argument or keep it in a local; use a `Ref`
  for a value another handler needs in the same tick (`pickedRef` on the
  board and the flow line page). The "`has` state is a live cell" entry in
  the gotchas below is jaclang's and is the opposite of this.
- **Calling an `async def` only makes a coroutine.** Nothing runs until it is
  awaited, and a browser space has no `asyncio`. `lib/run` is how the client
  starts work: `launch(save())` runs one without waiting, `together([a(),
  b()])` runs several and gives their results in order (each a `Kept`, read
  `.value`), `shared(load())` is one load several callers await.
- **A handler prop may be async.** Called as a statement its coroutine is
  dropped silently, so a component calls one as `launch(onSave())`, or hands
  it on as a value lambda (`lambda { onPick(id) }`, no `;`).
- **A coroutine can be awaited once**, and a dict that settles through a
  JavaScript promise comes back a plain object: hence `shared` and `Kept`.
- **A missing dict key raises in the browser** (`d["k"]` on a dict without
  `k`); test with `"k" in d`.
- **Tailwind scans the sources named by the `@source` lines** at the top of
  `styles/global.css`; a new top-level folder of pages or components needs
  a line there or its classes are dropped from the bundle.
- **An `impl` of an ability restates its event** (`impl W.answer with Root
  entry { ... }`).

## Architecture

Multi-tenant flow line and task tracker. **The account is the organization**:
its name is the `Organization` node under the account's root
(`GetOrganization`, `SaveOrganization` in `services/workspace`), which the
setup wizard writes. The app asks for no personal name; the people it tracks
are roster members.

### Server

- **`models.jac`**: every `node`/`edge`/`obj` archetype **and nothing else**.
  Archetype identity includes the module path, so **moving a declaration
  orphans persisted data**. It must also stay free of Python imports (see
  gotchas). The graph is boxed: `root ++> Projects ++> Project ++> Task`,
  `root ++> Members ++> Member`, `root ++> Roles ++> Role` and
  `root ++> WorkflowSteps ++> WorkflowStep` (that box also carries the flow
  line's name and template key) and `root ++> Logs ++> LogDay ++> LogEntry`
  (an entry hangs under its day; `days_between(root, since, until)` reads
  the days in a date range, filtered in the store's query) and
  `root ++> FilterSets ++> FilterSet` (named filter sets;
  the box also holds the board's own filters) and
  `root ++> Roles ++> Role ++> Responsibility` (a role's AI responsibilities,
  an `AI_RESPONSIBILITIES` key each) and `root ++> AgentRuns ++> AgentRun`
  (one run of a responsibility on a task, naming both by jid; readers
  `responsibilities_on_step`, `runs_of_task`, `run_by_key`); `Repo` and
  `GithubConnection` hang off the root directly.
  Typed edges: `AssignedTo`, `OnProject`, `HasRole` (a member's roles are
  edges to `Role` nodes; `MemberView.roles` and the `SaveMember` /
  `SetMemberRoles` inputs are still names), `HasRepo`, `By` (a log entry to
  its member).
  There is no edge between steps: a step keeps its outgoing transitions in
  its own `transitions` field (`{to, label, carries, trigger, github_label,
  keep_label}`; arrows saved before Sep 27 2026 said `trigger_label`, and
  `ensure_arrows` in `services/util.jac` renames it once per workspace,
  stamped `WorkflowSteps.arrows_at`, so a new reader of an arrow's label
  calls it first), so `DeleteStep`
  strips the removed step's id from every other step's list, and
  `step_view(s, steps)` reads incoming ids off the whole flow line and
  drops a transition to a step that is gone. **A task's project is its
  container** (no project edge), so every task has exactly one project and `CreateTask` refuses to create
  without an owned, active one; `AddRepo` needs a project for the same
  reason (the sync files issues under the repo's project). A box is made
  on first write by its get-or-create helper (`projects_box(root)` and
  friends); the cross-kind readers `projects_of`, `members_of`, `roles_of`
  and `steps_of` serve the walkers that aggregate from the root, and the
  task readers below serve every task walker. A `Member` stores
  `first_name` and `last_name`; `full_name()` is the display name.
- **`services/`**: the API, one folder per section (`projects`, `roster`,
  `tasks`, `board`, `log`, `flowlines`, `insights`, `assistant`,
  `roadmap` (`RoadmapSnapshot`, one project's dated tasks; `assistant`'s
  `AskOrPropose` is Ask's one input: `wants_change` decides question or change,
  then it answers or proposes, and it writes nothing), `agents` (a
  role's AI responsibilities, the workspace's AI switch on the `AgentRuns`
  box, off by default, and a task's runs; `ListResponsibilities` is a
  declared reader, `ListRuns` never cached; `runs.jac` queues a role's
  responsibilities from `landing_tail`, so every kind of move queues, and
  notes the workspace in the `ai_queue` docs-store index; `runner.jac` is a
  `@schedule` function like the GitHub sync that, per workspace under the
  `ai:<root>` lease, claims due runs in the workspace's pushed context and
  commits, awaits `review_pr` on the review service outside any context, then
  applies each answer in a fresh context only if the run is still on the
  attempt that asked (a run whose `lease_until` lapsed is reclaimed, which
  since 0.38 only follows a dead pod, so the agents gate's `worker_death_suite`
  kills the workers mid-review to see it: the scheduler holds a scheduled
  function across the service, so one tick runs at a time and a slow review
  also holds up every other workspace's); the
  installation token rides in the call because the review service may not
  read the graph; `FLOWLINE_FAKE_LLM`, `FLOWLINE_AI_INTERVAL_SECONDS`,
  `_BACKOFF_SECONDS` and `_LEASE_SECONDS` are the gates' knobs;
  `FLOWLINE_AGENTS_PAUSED=1` stops it claiming; `Task.ai_state`
  (queued or running, the row's AI chip) is kept by `settle_ai` at every
  write point that moves a run (queue, claim, apply, `RetryRun`,
  `CancelRun`), so a new one must call it too; `note_ai_outcome` keeps what the
  last settled review came to on the task (`ai_outcome`, `ai_comments`,
  `ai_blocking`, the row's chip after a run) wherever a run settles;
  `ListAgentRuns` pages the workspace's runs for the AI page, and
  `WorkspaceView.ai_open` is how many are open, for the sidebar;
  `metrics.jac` counts runs
  with plain `prometheus_client` counters, which `/metrics` serves only when
  `[scale.monitoring]` is on (CI turns it on; it is off for jachammer) and
  it merges several workers' files),
  `filters` (the
  saved-filter writers),
  `workspace` (`GetWorkspace`: the roster, projects, flow line, repos,
  roles, saved filter sets, flow line meta and GitHub
  connection in one read;
  `BoardSnapshot` fills its workspace fields from the same
  `workspace_view` helper, so there is one definition of those lists), and
  `github` with `github.jac`, `events.jac`, `schedule.jac` (the scheduled
  sync, a function, not a walker) and `util.jac`) plus
  `services/util.jac` for shared server-only helpers. Every endpoint walker
  is **`walker:prot`** (a signed-in caller only); there are no `:pub`
  walkers, and a plain `walker` or `def` is not served. The `find_*` lookup
  bases and the scheduled functions stay plain on purpose. Ability bodies sit
  in the module's impl annex, like every other body.
  **A box-scoped walker visits, it does not read from the root.** Its
  `Root entry` ability only decides where to go: `visit [here-->[?:Members]]
  else { report []; }` for a read (a GET never makes a box), `visit
  members_box(here)` for a write, `visit [target]` after `resolve` +
  `owned` for a jid-addressed row (the `find_task` / `find_step` /
  `find_project` / `find_member` lookup bases). The work happens in a
  `with <Box> entry` or `with <Row> entry` ability, where the traversal from
  the caller's root is the isolation and `root` is the caller's root when a
  sibling box is needed. Only the aggregators that page or sort across
  kinds (`BoardSnapshot`, `OverviewSnapshot`, `TaskCounts`, `ListTasks`
  without a project, `SyncGithub`) stay on the root with the `*_of`
  readers: carrying rows between abilities means walker `has` fields, and
  those ship in the response. The one
  exception is `services/github/events.jac`: `GithubEvent` is a webhook-protocol
  walker (`/webhook/GithubEvent`, never `/walker/`) whose caller is GitHub,
  authenticated by the runtime's signature check before the walker exists.
  It runs as the system identity and only queues the delivery in the shared
  docs store; `DrainGithubEvents` (and every `SyncGithub`) applies the queue
  in the workspace's own session, so no walker ever writes a foreign root.
- **No aggregator loads the task history.** A predicate inside a graph
  reference (`[box-->[?:Project]-->[?:Task, status != "Done"]]`) compiles
  to one SQL statement and loads only the matching rows (pushed: `==`,
  `!=`, `<`, `<=`, `>`, `>=`, a comma is AND, a trailing field name or
  `-field` orders, `[:n]` bounds; no OR, and a left side must be a declared
  field name, else E5094). The readers in `models.jac` are those queries:
  `open_tasks`, `done_since`, `done_before`, `working_tasks` (the working set across projects; the board reads
  its project's `project_working`), their `project_*` twins, the per-step
  lookups, the column readers (`step_column_peak` and
  friends, for the drag order) and the GitHub lookups (`tasks_by_issue`,
  `tasks_by_pr`, `children_of`, `status_peak`). Only `all_tasks`,
  `done_tasks` and `done_before` load history, and only a search (`q`, the
  palette too) or a `tag` filter on a history scope of `ListTasks` calls
  them: the store has no substring or list-membership predicate yet
  (jaseci-labs/jac#9413). Every other `older` / `done` / `all` page is
  answered in the store by `services/tasks/history.jac`: scope and filters
  become predicates, the sort an order ending in `Task.row_key` (the jid,
  so a page cut is exact), `[start:end]` the page. A total comes from the
  tallies; only under a filter is it `len()` of the reference, which on
  0.37.21 reads the matching rows for a signed-in caller (the store counts
  only without one, jaseci-labs/jac#9416), so the step sort walks columns
  with LIMIT windows instead of counting them. The filter set is chosen per request, so it builds the query from
  `jaclang.lib.jaclib` (`GraphQuery`, `QHop`, `QPred`, `QOrder`, `refs`),
  the parts a graph literal compiles to, over a fixed list of fields. Sort
  keys are fields kept by `Task.keep_keys` wherever title, category,
  priority or due date is written (`CreateTask`, `UpdateTask`,
  `file_issue_item`): `title_key` / `category_key` are `sort_text` (the
  lowercase text's UTF-8 as hex, one order under any collation, the order a
  Python sort of `.lower()` gives, which merging several parts needs),
  `priority_rank`, `due_key` (undated last); `ensure_keys` fills a project
  once (`Project.keys_at`), and a request that filled keys pages what it
  loaded, since the store cannot see those writes until the next one. A
  board column (the step sort and the `column` filter) is its own step plus,
  in the first column of a kind, one part per status of that kind with every
  current step id excluded (`board_columns`). All-time totals are tallies kept on write:
  `Project.task_total`, `done_total`, `seeded_done_total` (created already
  Done: history, not throughput), the Overview's weekly history
  (`Project.week_added` / `week_finished`, keyed by the week's Monday from
  `history_days` and `week_start`, filled once per project by
  `ensure_history`, which `TaskHistory`, `TaskCounts` and
  `OverviewSnapshot` call, and moved by
  `shift_history` on the same writes plus the sync's `reseed`) and
  `Projects.categories` (exact: `note_category` adds, `forget_category`
  drops after a two-row lookup).
  `count_task`, `rehome_task` and `Task.set_status` move them; `CreateTask`,
  `DeleteTask`, `UpdateTask` (category, re-parent), `file_issue_item` and
  the sync's date corrections (`reseed`) are the write points. A task
  carries `project_id` and `assignee_ids` (written wherever an `AssignedTo`
  edge or the container changes: `link_assignees`, `rehome_task`,
  `file_issue_item`, `ArchiveMember`), so `hydrate_rows` / `rows_from`
  build a page from fields plus `task_names` (two roster lists), never a
  hop; `to_view()` still hops and is for a single task. **A list reports
  `TaskRow`**, what the board row, the roadmap bar, the step
  panel and the Overview's queues render: the note's first line as
  `note_lead` (200 characters) and `checklist_done` / `checklist_total`
  instead of the notes and the items, and no `gh_assignees`,
  `gh_synced_at` or `pr_review_state`. `TaskView` is a `TaskRow` plus
  those (`obj TaskView(TaskRow)`, built as `TaskView(**vars(row), ...)`),
  reported by `GetTask` and every task write, so a page splices a reported
  view straight into its rows. The assistant's citations read
  `ListTaskTitles` (ids and titles of the working set), never a task page.
  `ensure_tallies(holder)` in `services/util.jac` fills tallies, link
  fields and a missing `done_at` for a project whose `tallies_at` is empty
  (one full load, once; `SaveProject` stamps a new project) and every
  counting or listing walker calls it first. Two runtime facts shape this:
  a field write is not visible to a pushed query later in the same
  request, only to the next one (verified on 0.37.18 in scratch apps,
  jaseci-labs/jac#9264, still open at 0.37.21), so a walker that writes
  and then looks the same row up keeps it in a local (the sync's lookup
  caches, `others()` in `MoveTask`, the `except_id` in `forget_category`);
  and nothing pushes an `in` yet: through 0.37.18 `jac fmt` collapsed
  `field in list` inside a filter into one name (`ninwanted`; fixed in
  0.37.19), so short lists loop one query per value and a GitHub page over
  `LOOKUP_ONE_BY_ONE` numbers runs one range query kept to the page in
  Python; a pushed `in` is a follow-up. Loading costs
  about 0.2 ms per Task row locally plus 1 to 2 ms per query, so a walker's
  time is its working set: 209 rows at 1,500 tasks is about 60 ms.
- **The browser caches a declared reader for 60 s; the task lists are
  never cached.** The runtime caches a walker call (key: walker plus fields,
  in-flight dedupe, cleared by `jacSetToken`/`jacLogout`) only when the
  served effects table (`endpointEffects` in the shell's `__jac_init__`)
  says `unknown: false, writes: []`; any other call invalidates every cached
  reader before and after it. The compiler's effect pass marks a body
  unknown on any call it cannot classify (`len`, `sorted`, `.sort`,
  `.append`, `str`, an `obj` constructor) and a writer on `++>`, `del` or an
  attribute assignment, so a cacheable reader keeps its abilities to
  `visit` and `report` and does the work in a same-module `def` under
  `@effects(reads=[...], writes=[])` (`import from
  services.compat.jaclang.lib.effects { effects }`): a decorated body is not
  scanned, its declaration is merged, a decorator on the walker itself is
  ignored, and a helper that another module imports is not recognised
  (`workspace_view`, imported by `board.jac`, lost its decorator;
  `GetWorkspace` reports through its own `read_workspace`), so a reader's
  helper is its own. **Import the stand-in, not `jaclang.lib.effects`.** Since
  0.38 the native kernel ignores the real decorator (jaseci-labs/jac#10410), so
  a helper with any unclassified call turns its reader `unknown`; a warm
  `.jac/cache` can hide that, so judge it on a cold boot. The stand-in is
  honoured because it compiles from source at a path ending in
  `jaclang/lib/effects.jac`, so do not move it; delete it and restore the
  import once a release carries jaseci-labs/jac#10447. Declared: `GetWorkspace`,
  `ListMembers`, `ListProjects`, `ListRoles`, `GetFlowLine`, `GetFlowLineMeta`,
  `ListRepos`, `GithubStatus`, `ListResponsibilities`. Never
  declare a task list (`BoardSnapshot`, `ListTasks`, `OverviewSnapshot`,
  `ListLogEntries`, `TaskCounts`, `TaskHistory`, `RoadmapSnapshot`,
  `ListStepTasks`): a colleague's move, a webhook drain applied on the
  server or a sync from another tab would be invisible for up to 60 s.
  The flip side: an unknown call flushes every cached reader before and
  after it (a walker's `reads` is always `["*"]`, so nothing narrows it), and
  every page fires a task list in the same batch as `GetWorkspace`, so the
  runtime's cache alone never serves the workspace on those pages. That is
  why `lib/workspace.jac` keeps its own: `loadWorkspace` answers the last
  view while it is younger than 60 s and shares one in-flight read,
  `rememberWorkspace(view)` lets the board prime it from `BoardSnapshot`
  (`BoardData` carries the whole `WorkspaceView`), `forgetWorkspace()`
  drops it and `forgetSession` drops it too. **Every client call site that
  writes roster data calls `forgetWorkspace()` right after the write, before
  its refetch** (members, projects, roles, steps and
  transitions, the template and flow line name, repos and their switches,
  the GitHub connection, a sync, an assignment to a project, a saved
  filter set, the org rename through `patchProfile`); a new writer must do
  the same or the next page shows the old roster for a minute. Recognition can vary between
  builds, so `tests/smoke/api_gate.py` asserts the served table per build
  (the readers cacheable, the task lists not, the mutators writing) and
  `browser_gate.py` counts the requests (board, flow line, roadmap, board
  make one `/user/me` and no `GetWorkspace`; a People-tab save then the
  roadmap makes exactly one). Since 0.38 a clean build ignores `@effects`
  (jaseci-labs/jac#10410); the stand-in above keeps the readers declared,
  and `EFFECTS_REGRESSION` in the API gate, empty now, names any reader
  that may only warn while a regression is open. The sidebar's projects
  list never reads the workspace: `rememberWorkspace` fires
  `flowline:workspace` and the sidebar
  redraws from `cachedProjects()`. The trap that hid the cache
  until Sep 2026: a server `def:pub` in a module the client imports
  (`statusChip` in `components/flowlines/kinds.jac`) makes that module
  register a partial effects table at load, which the runtime uses instead
  of the served one, so every walker took the writer path. No server
  `def:pub` in a client-imported module, ever; `kinds` is pinned client and
  exports with `:pub` (the browser gate's first check is this table).
- **List walkers page, and build their rows in a local.** A walker's public
  `has` fields are serialised into the response (`data.result`) beside
  `data.reports`, so an accumulator field (`has results`) ships every row a
  second time. Rows go in a local and are reported once. Anything that grows with history (`ListTasks`,
  `ListStepTasks`, `ListLogEntries`, the GitHub walkers) takes `page` /
  `page_size` (1-based, clamped by `page_bounds` in `services/util.jac`) and
  reports one page object (`TaskPage`, `LogPage`, or the GitHub dict) with
  `rows`, `has_more` and `total`. The scope and a category filter are
  pushed into the query (`pool_of`), the other filters and the sort run on
  those rows, and the page alone is hydrated. Roster-sized lists (members,
  projects, roles, repos, steps) stay whole. `ListTasks` has a `scope`:
  `working` (open plus Done reached in the last `done_days`, what the board
  renders, `older` counting what the cutoff left out from the tallies, on
  an unfiltered page only), `older`, `done`, `all`; `q` is a server-side
  title search ranked exact, prefix, contains (the palette and the
  assistant search through it). `scope_total` on every page is the
  scope's count with no filter on (the pool when the page loaded the whole
  scope, else a tally or one more pushed read). `ListLogEntries` orders a day
  by stamp, newest first, the order every view shows, so a page fetched
  behind the first only adds rows below what is on screen, and it pages
  in the store: whole days are skipped on `LogDay.entry_total` and a day
  answers its slice ordered by `LogEntry.sort_key` (the stamp as digits,
  then the jid, so unique), which makes a page load its own rows only.
  Both are kept on write by `note_entry` / `forget_entry` in `models.jac`,
  so a new writer of log entries must call them; a day from before them
  (`entry_total` -1) is keyed and counted once by `fill_day` on its first
  read. A GitHub import logs once per batch (`log_imports`, called at the
  end of `ImportIssues`, a sync pass and a drain): one issue keeps its own
  line, more grow the day's `Imported N issues from org/repo` line for that
  repo and status (`item_count`, no task). Task events are the log's only
  writers (`record_task_event`, `log_imports`); nothing writes an entry by
  hand. The log's counts (`log_totals`, the Overview's `logs`) read each
  day's `entry_total` and `member_counts`, kept by the
  same helpers; `fill_day` tallies a day written before them, once, and
  folds a backfill of more than `IMPORT_FOLD_MIN` single import lines for
  one repo and status into the day's batch line. The Overview's blocked
  reasons are one pushed query per blocked task (`blocked_lines`), no log
  load. `GetFlowLine` counts and
  `ListStepTasks` lists the same working set (`done_days`), so a done step
  shows recent Done the way the board's column does; the count's pass over
  that set also keeps each step's first two titles (`StepView.task_titles`,
  the panel's order), so the flow line page's close zoom reads them off
  the line and makes no request.
  The Overview adds up history through `TaskCounts` and its snapshot's
  tallies rather than loading it; `TaskTotals.done_by_day` (this week's
  moves to Done per weekday) comes from the week's Done rows it already
  reads. Every ordering ends in the jid, so a row cannot swap
  pages between two requests (sorts are stable, so a `jid` pass first and
  the real key second gives a deterministic tiebreak).
- **AI agents** (`services/agents/crew.jac`, `keys.jac`; `root ++> Agents ++> Agent`
  and `root ++> AiProviders ++> AiProvider`): an agent plays one `Role` (`role_id`),
  wakes on `steps` (jids) in its `projects` (empty means all) and runs on the
  workspace's own model (`model` is `provider:name`). `AGENT_TOOLS`, `AGENT_DUTIES`
  and `AI_PROVIDERS` in `constants.jac` are the registries. **Only a review agent
  runs** (`agent_reviews`: `read_pr` plus `comment_on_pr`): `queue_responsibilities`
  adds `agents_on_step` to the role's responsibilities, the runner's `claim` resolves
  an `AgentRun.responsibility_id` to a `Responsibility` or an `Agent`, and the run is
  recorded under `code_review`. Other agents are saved, drawn and switched on but
  never queue. **The canvas is a design:** `Agent.canvas` is cleaned by
  `clean_canvas` and the runner follows the agent's setup, never the graph.
  **Agents never use the platform's key.** A key is sealed with
  `FLOWLINE_SECRETS_KEY` (`seal` / `unseal`, Fernet), never reported (only
  `key_last`), opened in the runner's tenant context by `provider_credentials`, passed
  in `review_pr(api_key, api_base)` and held by the review thread for that call: the
  engine's `reviewer()` builds an uncached `Model` for it, because the per-thread
  model cache is keyed by name and would hand one workspace's key to the next. A
  custom OpenAI-compatible address must be public https (`base_problem`), since
  the web app calls it. Tokens count against `AiProviders.day_tokens`
  (`tokens_left`, `note_tokens`). Setup is checked server-side (`setup_problem`):
  a tool needing suggest or write access the agent lacks is refused, so a prompt can
  never widen access.
- **`constants.jac`**: `STATUSES`, `PRIORITIES`, `STEP_KINDS`, `KIND_COLORS`,
  `KIND_STATUS`, `STATUS_KIND` and `FLOW_LINE_TEMPLATES` as `glob`s shared by
  client dropdowns and server validation.
- **`main.jac`**: the site's entry (`app`, and the stylesheet import). It
  lists no walkers: `archwire.jac` puts `models`, `services.*` and `review.*`
  in the `api` space, and a module names another only through a wire there.

### The flow line drives the board

An org designs its own steps on `/flowlines` (`WorkflowStep` nodes under the
`WorkflowSteps` box, transitions stored on each step, cycles allowed on
purpose). **The
board's step groups ARE those steps**, in `sort_order`, stacked top to
bottom, so the two views cannot disagree. The feature was called "workflow"
until Aug 2026; the archetypes keep that name.

Each step carries a semantic `kind` (`start` / `active` / `handoff` /
`blocked` / `done`) behind the user's chosen name. **Roughly thirty places key
behavior on what a status MEANS** (`Done` is terminal, `Blocked` needs
attention, `Review` is a handoff), so every task write sets `step_id` *and*
the mapped legacy `status` via `KIND_STATUS`. Insights, GitHub sync, the
assistant and the log therefore never learn what a step is; keep it that way
rather than teaching them.

**Write `status` through `Task.set_status(status, stamp)`, never by
assignment** (a constructor passes `done_at` itself). It stamps `done_at`
when a task enters Done and clears it when it leaves; `done_day(t)` and
`moved_to_done(t)` in `services/util.jac` are the done date (falling back to
`updated_at` on older rows) and the rule that a task created straight into
Done is history, not throughput (`seeded_done` in `models.jac`, which the
`seeded_done_total` tally counts). The Overview's weekly Done count,
`TaskHistory` (burn-up, throughput), the snapshot's done-in-period and the
board's working scope (the pushed `done_at >= cutoff`, the same test as
`done_day` once `ensure_tallies` has filled every Done row's `done_at`) all
read those two, so they agree. `set_status` also moves the project's Done
tallies, which is one more reason never to assign `status`. A GitHub import writes the
issue's own `created_at` and `closed_at`, so a closed issue lands in the week
it was really closed and ages out of the board like any other task;
`SyncGithub(full=True)` re-walks a repo and corrects rows an earlier import
stamped with the sync time.

**The flow line automates itself.** A step's entry rules
(`needs_due_date`, `needs_pr`, `WorkflowStep.refusal`) gate every move onto
it: `MoveTask` / `UpdateTask` keep the step and report `TaskView.refused`,
`CreateTask` creates nothing, and the pages check first with
`moveRefusal` (`components/flowlines/kinds.jac`). A transition's `trigger`
(`TRANSITION_TRIGGERS`: `label` with its `github_label`, `pr_merged`,
`changes_requested`) moves a task out of the step it leaves when the sync or
a drain sees the fact: `follow_trigger` / `land_on_step` in
`services/tasks/tasks.jac` (a drag's landing, hand-off and log line), called
from `services/github/github.jac`. Labels fire on being newly added
(`Task.gh_labels` / `pr_labels` hold what was seen), a PR links to the task
whose issue its body closes (`pr_task`), and a merge a `pr_merged` arrow
takes skips the repo's `auto_done`. `tests/smoke/automation_gate.py` drives
all of it against the stub.

Tasks with an empty `step_id` (written before flow lines existed, or whose step
was deleted) fall back to `STATUS_KIND[status]` and render in the first group
of that kind (the board's `columnKeyOf`, the roadmap's `stepGroups`); an org with no flow line at all falls back to `STATUSES`. Both
fallbacks are load-bearing: do not assume a task has a step.

### Every page is scoped to one project

The board, the flow line and the roadmap show one project; the Overview is
workspace-wide. **The project is a scope, not a filter**: it lives in this
browser under `PROJECT_KEY` (`lib/project.jac`, `currentProject()`), and
the sidebar's Projects list, the pages' `ProjectLine` picker (the only
picker on a phone) and a default all go through `pickProject(id)`, which
stores it and fires a `flowline:project` window event every mounted page
listens to. `BOARD_FILTERS` has no project key and a saved set never
carries one; `forgetSession` clears the pick with the other session keys.
`BoardSnapshot`, `GetFlowLine` and `ListStepTasks` take `project_id`, and
an empty id is the default project: `default_project(root)` in
`models.jac`, the earliest-created active one (`Project.created_at`,
stamped by `SaveProject`; a project from before the stamp sorts first, then
name, then jid). `BoardSnapshot` answers the default for a foreign,
archived or unknown id too and reports the project it used
(`BoardData.project_id`), and the board then calls `pickProject` with it so
every page follows. `RoadmapSnapshot` needs a project (a missing or
foreign one reads empty). The client's copy of the rule is
`defaultProject(projects)` in `lib/filters.jac`. Picking another project
fetches its working set (`setProjectFilter` calls `loadBoard`); the rows on
screen stay until the new set lands: `matches` filters rows by project only
while `loadedProject` (the project the loaded rows belong to) equals
`fProject`, else every row would blank for the length of the fetch. The API gate's parity suite reads both walkers per
project and sums them.

### Security model: the one thing not to regress

Isolation is structural: authenticated walkers run on the caller's own root, so
`[root --> …]` cannot reach another tenant. `jobj(id)` is owner-gated on
0.37.7 (a foreign root or node resolves to `None`, even for the system
identity), **but resolution is still not authorization.** Every jid-addressed
mutation must call `owned(holder, target)` (or go through the `find_task`
lookup base) before touching anything. `owned` climbs
container edges (at most three hops: task, project, box; log entry, day,
box; or responsibility, role, box) and compares each
parent's jid with the caller's root. `Root` is not a runtime name in
`models.jac`, so nothing there may `isinstance(x, Root)`. That gate is also why
the webhook receiver cannot apply a delivery itself: it queues, the tenant
drains (see `services/github/events.jac`).

**An uncaught walker exception returns its message to the browser** as a 500
`EXECUTION_ERROR` (since jac 0.37.18 the traceback goes to the server log
only), and a message can still carry a URL or a config hint. Anything that can fail outside our control (the LLM, GitHub) is
caught inside the walker, logged server-side with the operator hint, and
reported as an empty or `{"ok": False, ...}` result; the client shows a plain
"not available right now". See `_llm_failed` in `services/assistant/assistant.jac`
and `gh_request` in `services/github/util.jac`.

Watch the container variable inside abilities: in a `Task`/`LogDay` entry
ability `here` is the *task or day*, not the root; the caller's root is
`root`. Getting this wrong silently drops assignee and project links rather
than erroring.

**Webhook deliveries never touch a tenant graph from the receiver.**
`GithubEvent` (system identity) checks the `installation.id` against the
`gh_installations` index that `CompleteGithubInstall` writes, drops the App's
own echoes, and inserts the delivery into `gh_deliveries` keyed by GitHub's
delivery id, so a redelivery is a primary-key no-op. `drain_deliveries` runs
in the tenant's session (from `DrainGithubEvents` or the start of
`SyncGithub`), reads only its own installation's rows and only when the index
binds that installation to this root (the workspace that last connected it),
drops items older than the task's last applied `updated_at`, stamps the log
with the event's own time, and applies through the helpers the poll uses.
Neither side calls GitHub. Two write-backs ride on moves, both through
`services/github/util.jac` (not `services/github/github.jac`: that module
imports `tasks`, so `tasks` cannot import it back) and both per repo, off by
default. `sync_issue_state` (`auto_close`): a move that crosses Done closes
the issue (landing) or reopens it (leaving). `sync_step_labels`
(`label_sync`): crossing an arrow with a `github_label` adds it (to the PR
when the arrow carries one and a PR is linked), leaving a step takes the
labels of arrows into it off unless `keep_label`, and the task's
`gh_labels` / `pr_labels` move with each write so the next poll does not read
it as new. Both run in `MoveTask`, `UpdateTask` and the trigger moves
(`landing_tail`), ride on the move's own log line, and never block it; the
receiver drops the App's echo by sender login. An issue reopened on GitHub
does not move its task, a label removed there moves nothing, and titles and
assignees are never written back.

**No walker a page load calls reaches GitHub.** The poll is
`sync_connected_workspaces` in `services/github/schedule.jac`, a plain `def`
under `@schedule(trigger=ScheduleTrigger.STATIC, interval=SYNC_INTERVAL_SECONDS)`
(300 s; `FLOWLINE_SYNC_INTERVAL_SECONDS` overrides it for the gates, CI
uses 30), registered by its import in `main.jac` like a walker. It runs in
the app workers as the system identity, one worker per tick through the
runtime's `sched:` lease on the Postgres store, takes the
`FLOWLINE_SYNC_MAX_WORKSPACES` (20) rows of the `gh_installations` index whose
pass is oldest (`due_installations`, ordering on `synced_at` and falling back
to `bound_at`, so one slow workspace delays the rest by a tick instead of
blocking them and every workspace comes up within
ceil(workspaces / the cap) ticks; `note_sync_at` stamps every row the tick
takes, including one whose pass failed or whose lease was held elsewhere, or
it would hold the head of the queue), skips a workspace bound inside the last
interval (still being set up on its GitHub page), takes the per-workspace
lease `sync:<root jid>` (`acquire_sync_lease`, `SYNC_LEASE_SECONDS` = 240,
released after the pass) and spawns `SyncGithub(auto=True)` inside a pushed
context on that workspace's root (`Jac.create_j_context(user_root=jid)` +
`push_request_context`; `here` and `root` in the walker are that root, so
`owned()` works unchanged), commits, closes, and logs one `flowline.github`
line per workspace with the counts. A row whose root is gone
(`MissingAnchorError` from `create_j_context`) or holds no connection for
that installation is dropped there (`release_binding`, a delete that names
the root it read); an invalid connection keeps its row for `unsuspend`. Schedule a function, never a walker: a
decorated walker loses its `/walker/` route and logs a spurious error per
fire (seen on 0.37.18). Since 0.37.20 the runtime claims each static tick
once per service (jaseci-labs/jac#9201); the per-workspace lease stays,
since it also keeps the schedule out of a workspace someone is syncing by
hand. `SyncGithub` keeps drain-then-poll: the auto cooldown (1 min quiet,
15 min while deliveries are live, both shorter than never) gates only the
poll, the token is minted only when a poll will run, an invalid connection
reports `invalid` without a call, and a manual sync (`auto=False`) holds the
same lease with owner `manual` so the schedule stays out of a workspace
someone is syncing by hand. A pass that reaches the end of every stream
rewrites the repo's stored open issue and pull request pages
(`gh_repo_lists` in the docs store, keyed by repo jid, kind and state;
`RemoveRepo` drops them); `ListRepoIssues` / `ListRepoPulls` answer page 1
from that store with `synced_at` and `stale` and call GitHub only with
`refresh=True` (the page's Refresh button, and once for a repo with no
stored page yet) or for a later page. The board spawns no `SyncGithub` on
open; it keeps `DrainGithubEvents` on its timers and the manual Sync
button. The webhook gate asserts a board and GitHub page read make no stub
call (the stub records each call's bearer), and that the scheduled pass
syncs a workspace nobody opens; the browser gate asserts a board open
spawns no sync. The webhook gate's own drain checks stay deterministic
because every workspace it drives is inside the grace window or holds the
manual lease, so add a manual `SyncGithub` after a new workspace's connect
if a section grows past one interval.

### Client

File-based routing, one file a route, flat under `pages/`:

| Path | File | Access |
| --- | --- | --- |
| `/` | `pages/index.jac` | public landing page |
| `/login` | `pages/login.jac` | public; `?mode=signup` opens the signup tab |
| `/flowlines`, `/board`, `/roadmap`, `/overview`, `/ai`, `/agent`, `/workspace`, `/setup` | `pages/<name>.jac` | signed in: the layout sends anyone else to `/login` |
| `/github` | `pages/github.jac` | the GitHub App's callback and setup URL: renders the Workspace page on its GitHub section |

- **`pages/layout.jac` is path-aware**: app chrome renders only for
  authenticated, non-public paths (`PUBLIC_PATHS`), otherwise the landing page
  would show two navs. The chrome lives in `components/chrome/`:
  a left sidebar at lg (1024px) and up (the workspace name, search, Overview,
  AI, the Projects list, then Ask, Workspace and the account card with the theme
  and Sign out), and below lg a header over a four-tab bar (Overview, Board, Ask,
  More). **A project's views are tabs, not sidebar pages:** Board, Flow line and
  Roadmap share `components/common/ProjectHead` (the project's name, which is the
  picker, and the tabs, each a route), with `LineBar`, the steps joined by one
  line, as its children on the board and the roadmap. `NAV_PAGES` in
  `CommandPalette.jac` still lists every page, for the palette and the phone's
  title. `components/assistant/AssistantDock`
  (Ask) is mounted once: a docked column at 1280px and up, a sheet below.
  `/setup` gets only the setup bar (mark and Sign out).
- **`/workspace` is every setting, one section at a time**: Organization, People,
  Projects, Roles, GitHub and Preferences (the theme) as panels from
  `components/workspace/`; a rail picks the section drawn and `?tab=<section>`
  names it. Only the chosen section is mounted, so GitHub starts only when opened.
  **`/ai` is everything AI** (`pages/(auth)/ai.jac`, `components/ai/`): the switch
  (`AiSwitch`, `SetAiEnabled`; turning it on asks first through `ConsentDialog`,
  and `WhatIsSent` says what leaves the server, including that Ask does not
  depend on this switch), the workspace's runs (`ListAgentRuns`, polled while
  one is open), each role's responsibilities (`components/workspace/roles/`: a
  line each with its own switch, add buttons from `AI_RESPONSIBILITIES`, and the
  editor dialog) and the review service's status. The Roles section only shows a
  chip per responsibility, linking there, which is why the workspace page still
  reads `ListResponsibilities`; a free-text role has no `Role` node, so it gets
  none until it is added as a role.
  The page loads one `GetWorkspace` and hands the Projects and Roles
  sections their lists as props (open counts are the projects' own
  tallies), so a jump between sections is a scroll, not a request; a section's write
  calls `forgetWorkspace()` and awaits the page's `loadAll` (`onChanged`)
  rather than refetching a list of its own. `/github` opens this page on the
  GitHub section (`initialTab` reads the path), where `GithubSection`
  finishes an install round trip and moves the address to
  `/workspace?tab=github`; the section's own list view rides in `?view=`.
- **`/ai` has three tabs** (`?tab=agents|models|runs`; `AiTabs`): Agents
  (`components/agents/AgentsPanel`: the list, a five-step create dialog and its
  steps, `lib/agents` for drafts and statuses), Models and keys (`KeysPanel`,
  `ProviderCard`, `LimitsCard`) and the runs and responsibilities the page was before.
  **`/agent?id=`** (`pages/(auth)/agent.jac`, `components/agents/canvas/`) is one
  agent's canvas: nodes dragged by their header with pointer capture, connected by
  clicking a right port then a left port, edited in `NodeInspector`, saved with
  `SaveAgentCanvas`. The When node is the agent's own setup, so it saves through
  `SaveAgent`. Its "Check flow" is client-side (`lib/canvas.flowProblems`); there is no
  run on the canvas. `node` and `test` are Jac keywords: neither can name a parameter or an
  ability.
- Pages are **thin stateful shells**: they own `has` state and handlers (bodies
  in `.impl.jac` annexes under `pages/(auth)/impl/`) and compose presentational
  components from `components/<area>/` (`chrome`, `board`, `roadmap`,
  `dashboard` for the Overview, `flowlines`, `workspace`, `github`, `roster`,
  `projects`, `assistant`, `auth`, `landing`, `common`). **A component is at
  most 100 lines**: split into small files rather than growing one.
- Form-heavy dialogs take a `dict` plus one `onField(key, value)` callback
  rather than a dozen props.
- **`components/ui/`** is jac-shadcn: import only, never edit. When a
  registry component ships broken, keep the fixed copy under a name
  `jac install --shadcn <name>` cannot write to, or the next install
  silently restores the bug: `toaster.jac` (not `sonner.jac`). The
  Checkbox once needed the same treatment (`tickbox.jac`, for a stray
  `# noqa` text node); the registry copy at jac 0.34.14 is clean, so
  `checkbox.jac` is imported directly again.
- **A list paints after its first page; the rest lands behind it.** The
  board's first load (`loadBoard`, `paintPages`) shows page 1 of
  `BoardSnapshot` and appends the pages behind it (the working set is one
  `sort_order` run, so a later page lands under the rows on screen; the
  newest load owns the state through `loadReqRef`); a refetch keeps its
  rows until the whole set is in.
- **A page fires the workspace read beside its own data, never after it.**
  `lib/workspace.jac` `loadWorkspace()` answers a dict keyed like
  `WorkspaceView` plus `ok` from its minute-long cache, or spawns
  `GetWorkspace` (the empty shape on failure, so a page keeps its own
  failed-load handling). Every page other than the
  board calls it as `loadShared` together with its own walker
  (`w.Promise.all(jobs)`), and no page awaits more than two calls in
  sequence on mount; only the GitHub section has a dependent third (the
  issue list once the repo is known). A refetch of one list after a save may still
  call that list's walker. Its two helpers are pinned `"client"` in
  `jac.toml`, like `lib/utils`.
- **`lib/session.jac`** wraps `/user/me` (the runtime exports no helper)
  and reads it once per page load: `fetchMe` keeps the in-flight promise and
  the answer in module state, `fetchProfile` / `fetchOrgName` and the
  layout's `loadMe` go through it, and `patchProfile` or `forgetSession`
  drops it. `jacIsLoggedIn()` only sees that a token is stored, so a 401
  from `/user/me` ends the session (`forgetSession` + `jacLogout`, keeping
  the `flowline_session` marker for the login page's "expired" note), and
  `/login` and the landing page ask `checkSession()` before trusting a
  token; the board sends a visitor to `/setup` only while signed in.
  **`lib/dates.jac`** owns the calendar rules (`todayIso`, `daysUntil`,
  `dueTone`, `dueLabel`): the board row, the step header and the overview
  all derive "overdue" from it, so change it there or nowhere.
- **`components/common/`** holds the shared bits: `Avatar.jac` (initials
  avatars on eight fixed fills hashed from the name, `AvatarStack` for
  assignees), `KindGlyph.jac` (a step kind as a glyph), `StepName.jac` (a
  step's swatch plus name), `StepBadge.jac` (a step as a solid pill, plus
  `stepWash` / `stepInk` / `stepSolid` class helpers), `ProjectLine.jac`
  (the project picker above a scoped page's title), `CommandPalette.jac`
  (⌘K), `ErrorNote`, `LoadFailed`, `glyphs`, `Markdown`.
- **The visual system lives in `styles/global.css`.** One token layer
  (`--bg-*`, `--text-*`, `--border-*`, `--accent`, `--danger`, `--ai`,
  `--status-*`, `--project-*`, `--avatar-*`, both themes) with the shadcn
  names aliased onto it, so `components/ui/` follows unedited. Geist for UI,
  Geist Mono only for data (`brand/` still draws the og image in Archivo and
  Plex). The accent is for the primary button, focus rings, checked
  controls and the logo only. Toolbar controls are 28px with one solid
  border; radius steps by role (4 kbd, 6 controls and rows, 8 menus, 12
  dialogs), and only avatars, dots and progress bars are round. Shared classes (`.page-title`, `.meta`, `.num`, `.toolbar`,
  `.toolbar-filter`, `.data-table`, `.step-swatch` ...) are defined there;
  the two that dress registry primitives sit outside `@layer` so they beat
  the primitives' utilities. Nothing renders below 12px, labels are
  sentence case, and only floating layers cast a shadow.
- **Dashed teal means AI, and nothing else does.** `--ai` shows only on the AI
  mark (`components/common/AiMark`, a dashed ring that turns while a run works),
  `.ai-chip` and `.ai-card`. Dashed means AI drew it or is working on it and a
  person has not settled it: a proposal, a run in flight, a review that wants an
  answer. Applied or settled work is an ordinary solid surface (`ai-chip-settled`,
  or `Task added` on a proposal). A pending `create_task` or `move_task` proposal
  is also drawn dashed on the board (`lib/proposal`, `ProposalRow`) until Apply or
  Dismiss clears it.
- **A step's colour is information, not decoration.** It shows only on
  the 14px status icon (whose shape carries the kind): no washes, solid
  pills or tinted bands. `--step-<key>` in `styles/global.css` for both
  palettes; the tables in `components/flowlines/kinds.jac` only name them
  (`bg-step-sky`). A new colour key needs a token in both palettes, and its
  key is what persists (`rose` renders orchid, clear of the andon red).
- **One task sheet everywhere.** `components/board/TaskDialog` is a right-side
  sheet for an existing task (route breadcrumb, Move menu, properties, the AI
  review, notes, checklist, and "Travel so far" from `ListLogEntries` with
  `task_id`). It shows Step, People, Due and Priority and any field with a value;
  an empty one is a chip that reveals its row (`OPTIONAL_FIELDS`), and the foot
  with Save appears only once a field differs from how the sheet opened. A new
  task is `NewTaskDialog`, a short centred dialog the board alone opens; only the
  board passes `beside`
  so it stays non-modal next to the step groups. Clicking a step in the flow line
  page's view mode floats `StepTasksPanel` over the diagram (a bottom sheet on
  phones), and a row opens the sheet on the same form dict and the same
  `UpdateTask` / `DeleteTask` walkers the board drives it with. `/roadmap`
  opens it from a bar. **`UpdateTask` overwrites every field**, so each page
  that opens the sheet must carry `start_date` in its form and pass it on
  save, or a save clears it.
  **The sheet loads the open task's `TaskView` itself** (`GetTask` in its
  entry ability, since a list row carries no notes or checklist items): the
  checklist stays in the sheet's own state, the notes go to the page's form
  through `onLoaded` (the page seeds `"notes": ""` on open and the board
  rebases `baseForm` too, so the load never reads as an edit), and Save
  stays off until the view lands, or it would write empty notes over the
  real ones.
- **A task's checklist is not part of the form.** `Task.checklist` is written
  only by `AddChecklistItem` / `SetChecklistItem` / `RemoveChecklistItem`,
  each applied at once from `components/board/Checklist.jac`, so a sheet
  save (`UpdateTask` overwrites every field it is sent) cannot clobber it. A
  page that opens `TaskDialog` passes `taskId`, `onLoaded` and an
  `onChecklist` that swaps the reported view into its rows (its
  `checklist_done` / `checklist_total` are what the row shows).
- **The board polls, it does not react to focus.** `BoardSnapshot` every
  `POLL_MS` (60 s); a tab return refetches only when the snapshot on screen
  is older than that; `DrainGithubEvents` every `DRAIN_MS` (20 s) only while
  `webhook_live` (the workspace view: a delivery inside the server's
  `LIVE_WINDOW_MINUTES`, or a drain that just landed rows), otherwise once
  per poll ahead of the refresh. It never spawns `SyncGithub` on open: the
  server schedule polls (see the GitHub section above).
- **The board's filters live on the account.** `SetBoardFilters` saves
  them 800 ms after a change (and on unmount); `BoardSnapshot` with
  `with_workspace` carries them back, and the board takes them on its first
  load only, so a later `loadAll` never reverts a change in flight. A
  stored dict keeps only the keys set away from their default
  (`BOARD_FILTERS` in `constants.jac`), so a new board filter needs a key
  there plus a line in `boardFilters`, `adoptFilters` and `filterSummary`
  (`lib/filters.jac`), or it neither saves nor restores. `lib/filters` also
  keeps this browser's copy for the first frame. The board's title search
  is never saved.
- **Named filter sets are the board's.** `components/common/FilterSets.jac`
  is the menu beside the board's filters; `FILTER_SET_PAGES` is
  `["board"]`, a set's keys come from `FILTER_TABLES` in `constants.jac`,
  and the server drops any other key.
- **The board is the flow line's steps, stacked.** `components/board/`:
  `FilterBar` (one Filter menu, active filters as chips, then search and
  Display), `StepGroup` (a `StepHeader` bar, then its rows; a drop
  on the group moves the task there, and Done folds by default and pages
  its older history through `OlderDone`), `TaskLine` (a row: `RowShell`
  for click, Enter, M and drag-beside, `TaskTitle`, then `TaskCells` from
  lg up on the `ROW_COLUMNS` grid under `ColumnHeads`, or `TaskMetaLine`
  below lg, and `RowMove`, the step menu, mounted only while open).
  Tailwind only sees class names written out whole in source, so a
  responsive variant is its own literal (`ROW_COLUMNS`), never built by
  string replacement. The rows answer the room they have, not the window: under
  860px of board (Ask docked at 1280 to 1500, or a small window) `.board-rows`
  drops the GitHub column through `--row-cols-tight`. The grid's widths are the `--row-cols` variable
  (default in `styles/global.css`); `ColumnHeads` lets the user resize the
  four data columns (People, Due, GitHub, AI; a High flag and the checklist
  count sit beside the title) (a double-click fits one to the cells tagged
  `data-col`, the Display menu resets) and keeps them in this browser
  (`columnWidths.jac`).
- **Board deep links**: `/board?task=<id>` opens a task, `/board?new=1` the
  new-task sheet (setup lands there after applying a template); an already
  mounted board listens for `flowline:open-task` / `flowline:new-task` instead
  (the palette uses both paths).
- **A log entry's `member_name` is every assignee comma-joined**, so split
  it before comparing to a member.
- **`brand/logo.jac`** generates every logo variant into `assets/brand/` and
  **`brand/social.jac`** draws `og-image.png` (fonts from `node_modules`, so
  `jac install` first); edit the generators, not their output. Reference brand
  assets as **`/static/...`**, not `/assets/...`: Vite owns `/assets/*` at
  build time.

### Deploy sizing

**This section describes the jaclang deployment (jac-scale, jachammer). None
of it has been carried to neojac**: `jac.toml` has no `[apps]`, `[scale]` or
`[serve]` tables now, and the review service runs inside the one program.

Two apps: `[apps.flowline]` (`kind = "web-app"`, `entry-point = "main"`) and
`[apps.pr_review]` (`kind = "service"`, `entry-point = "review.service"`), so
a deploy runs three Deployments (gateway, `flowline`, `pr-review`); an
`[apps]` table forbids `kind`/`entry-point` under `[project]`. The web app
pod is sized in `[scale.kubernetes]` (`cpu_request`, `cpu_limit`,
`memory_request`, `memory_limit`), the gateway in `[scale.gateway]`, the
review pod in `[apps.pr_review.scale]` (with `rpc_timeout = 300`: a bridged
call's default 10 s would cut every review short). On jac 0.37.7 an `[apps]`
table made the deploy skip the client bundle (flowline-dev went API-only on
2026-09-08, PR #176); 0.37.11+ builds it, and the deploy gate checks the dry
run says so. Locally a plain `jac run` loads the review service into the web
app's process; `jac run flowline --fleet` runs it apart, logging to
`.jac/logs/<app>.log`. The web app reaches it through `def:protect`
functions it awaits (a bridged walker's reports join the caller's when
colocated, so functions, not walkers); a call with no user behind it carries
`JAC_BRIDGE_TOKEN` and runs as `__bridge__`, which owns no workspace, so the
service never reads or writes a tenant graph. **The token is a pod's start
-time env**: `[scale.secrets]` declares it, it must be set before the deploy
that ships the service, and a change needs a deploy of new source (a redeploy
of unchanged source keeps the pods; jachammer test project, 2026-10-14). The
outbox (un-awaited cross-app spawns) is not used: with more than one worker
process it never delivers (jaseci-labs/jac#9881). The worker count is fixed:
`[serve.workers] count = "2"` becomes `JAC_SERVE_WORKERS=2`
on every pod (the gateway and the review pod have no override of their own);
keep it equal to the cores in `cpu_limit` (#140). Never write `"auto"`
there: the manifest builder resolves it on the deploying machine, not in
the pod (this Mac renders 10). The HPA scales on memory too (80% of the
request), so a request below the idle footprint pins the deployment at
`max_replicas`. **The gateway gets an HPA of its own** with the same
`[scale.kubernetes]` bounds unless `[scale.gateway.hpa]` sets them (it does:
1 to 2); four gateway pods on dev (2026-09-14) were that inheritance plus a
512Mi request sized for one worker while `[serve.workers]` gives the gateway
two. `[scale.monitoring]` and `[scale.gateway.logs]` stay off: jachammer
refuses a deploy that turns on monitoring, logs or tracing of its own, and
each would add a per-node DaemonSet (node-exporter, Alloy) to the shared
cluster. The monitoring switch also gates `/metrics`, so a deployed pod
serves none; the deploy gate checks the gateway range.
The dry-run command above renders the manifests locally
once `bundle_storage_class` is set to any name (a placeholder for the RWX
check that a real deploy satisfies on the platform); `tests/smoke/
deploy_gate.py` asserts its transcript in CI.

**`[apps.flowline] entry-point` is the dotted module name, `main`.** jac 0.37.12+
refuses `"main.jac"` on load. The jachammer deploy manager used to check the
key as a file path, so between the pin bump and the platform's 2026-09-14
release the line had to be omitted entirely (jaseci-labs/jacBuilder#1806,
fixed by its #1808); the platform now resolves either spelling to the file.

## Jac gotchas that have already cost real debugging time

These were met on jaclang (0.34 to 0.38). Each is kept because the code still
carries its defence; none has been checked again on neojac except where "What
the move to neojac changed" above says otherwise, so test before relying on
one.

- **A computed key does not survive a dict-literal spread.** `{**form, key: v}`
  compiles to JS `{...form, key: v}`, a *literal* `"key"` property, so bound
  inputs freeze. Use `updated = {**form}; updated[key] = v; form = updated;`.
- **Never name a module after an npm package it imports.**
  `components/ui/sonner.jac` importing `"sonner"` resolved to itself → infinite
  React mount loop that pinned the main thread. It lives in `toaster.jac`.
- **No Python imports in modules the client imports types from.** A stray
  `import datetime` in `models.jac` dragged `@jac/wasm_host` into the browser
  bundle and broke the build; that helper lives in `services/util.jac`.
- **Elements directly inside `{if …}` slots need explicit `key` props.**
- **`xs and xs[0].field` is not a safe guard.** A bare `and` compiles to a
  JS `&&`, and an empty array is truthy in JS, so the guard passes and the
  index throws at render time. Guard with `len(xs) > 0`. (A plain
  `xs[0] if xs else ...` ternary does get the truthiness helper; only the
  `and` form loses it.)
- **`jac check` does not catch a missing import inside a walker.** A `glob`
  or edge name that was never imported (`STATUS_KIND`, `ForProject`) still
  type-checks clean, then raises `name '...' is not defined` at request time
  and 500s the walker. Only running the endpoint finds it, which is what the
  API gate suite is for. The same goes for a name a release dropped from a
  runtime module: `open_docs_store` left `jaclang.server.shared_store` in
  0.37.21 (jaseci-labs/jac#9241), every file still type-checked, and only
  `jac run` reported it. Boot the app after every pin bump.
- **A `#` comment among JSX children renders as visible text.** Comments are
  only comments outside the JSX tree; inside it they become a text node and
  ship to the page. Keep notes in the docstring or above the `return`.
- **A page method named `set<Field>` collides with the state setter.** A
  `has zoom: float` compiles to a state cell plus a `setZoom` binding, so a
  `def setZoom` in the same component is a duplicate declaration and the
  whole Vite build fails with a 503 at request time (`jac check` passes:
  the clash only exists in the emitted JS). Name the method something else.
  Worse, an **imported function** named `set<Field>` doesn't even fail the
  build: the generated setter shadows the import silently, so every call
  updates React state instead of doing its job (issue #131, `setThemePref`
  vs `has themePref`). Never declare a `has` whose setter name an import uses.
- **A docstring as the first statement of a plain `def` is a parse error**:
  use a `#` comment above the `def`.
- **A page mounts once, because the layout reads `jacIsLoggedIn()` at render
  time.** Until Sep 2026 it read it in `can with entry` (an effect), so every
  full load painted a bare page first and then remounted it inside the
  chrome, and the pages grew defences that must stay: a one-shot URL param
  is read in entry but consumed in the effect that acts on it (see
  `pendingTaskId` on the board), and a call that must reach the server
  exactly once (the GitHub install completion, #187) strips the param and
  starts the call BEFORE the first await, keeps the in-flight promise in
  module state, and awaits that same promise from every mount. Keep those
  patterns: a `has` flag or a `Ref` is per instance, and a remount is still
  one route change away.
- **A new page opens at its top.** The layout resets the scroll on a path
  change, in a layout effect so it runs before a page's own effects and a
  section's deep link still lands; Back and Forward keep what the browser restores
  (a capture-phase `popstate` listener says which it was: `@jac/runtime` does not
  export the router's navigation type).
- **The page is blank until the bundle runs, then paints its frame at
  once.** The HTML shell is an empty `#root` plus the bundle: there is no
  boot script, `jac.toml` carries plain metadata only. (An inline
  `[[client.app_meta_data.scripts]]` placeholder was tried on 2026-09-17;
  the jachammer deploy runner rewrites `jac.toml` while staging and cannot
  carry a multi-line string, so it failed every deploy and was dropped.)
  The header reads the cached workspace name and account from `lib/session.jac` (`flowline-org`,
  `flowline-account`, written when `/user/me` resolves), so it never shows
  the wordmark and then the name. A page renders its loaded frame with
  skeleton rows on the first data load only, sized by per-browser caches of
  the last visit (the `*_KEY` globs in `lib/session.jac`: the board's step
  count, overview, roadmap, GitHub, the board's filters, and the scoped
  project from `lib/project`). `forgetSession` clears every cache
  when a session starts or ends, so another account never inherits a name
  or a shape. The swap to
  the content goes through `components/common/Reveal` (a 150ms cross-fade in
  one grid cell, so no frame in between is blank; the frame comes back if
  `ready` drops with nothing on screen, a retry after a failed first load)
  and a page never re-skeletons: a refetch keeps the rows under `aria-busy`
  and shows `components/common/Busy` after 300ms.
- **`{if}` inside a `{for}` slot body takes no braces** (`if x { <li/> }`,
  not `{if x {…}}`): the compiler rejects the wrapped form (E2023).
- **Placement is inferred and pinned in `jac.toml`, never in source.** Since
  jac 0.35 the `cl`/`sv` markers are syntax errors; `[placement.pins]` is the
  override. `models` and every `services` module carry a module-level
  `"server"` pin, keyed by the dotted path (`"services.github.events"`):
  without it a page's plain import of a walker pulls the whole module
  (abilities included) into the browser bundle and the build dies with
  "Client pathway failed to lower this edge reference shape". **A new
  service module needs its own pin line.** Since 0.37.23 a pin is placement
  only: it never exposes a walker, `:protect` does. The three `lib/utils`
  helpers are pinned `"client"` because an evidence-free `def:pub` in a
  web-app is otherwise a server endpoint. `jac check <page> --placements`
  prints every verdict with its evidence.
- **`[placement] default = "server"` is load-bearing for deploys.** At the
  `"native"` default, `jac build --as client` (the path a jachammer deploy
  runs) compiles pure `constants.jac` to wasm and the browser reads
  `STATUSES` through lazy stubs: the board dies with "X is not iterable"
  on the deployed bundle only. `jac run` never reproduces it, so verify a
  placement change with `jac build --as client main.jac` too.
- **`.jac/cache` can serve a stale build after editing an `.impl.jac`.** If a
  fix does not appear under `/compiled/…`, delete `.jac/cache` and
  `.jac/client/compiled`, then restart.
- **`max()`/`min()` over a list compiles to JS `Math.max(array)`, which is
  `NaN`.** Any guard like `max(xs) > 0` then silently fails. Compute peaks
  with an explicit loop in client code.
- **`len()` on a dict compiles to `.length`**, which is `undefined` on a plain
  JS object, so `len(d) > 0` is silently always false (it type-checks). Track
  emptiness with a separate `bool` field. `len()` on a list is fine.
- **A local in a nested `def` or an `impl` must not reuse an enclosing name.**
  The client codegen declares a local with `let` only when no enclosing
  scope has the name, so `what = asked` in a component helper assigned to
  the `what` prop (a `const`: "Assignment to constant variable" at runtime),
  and a `rows` local in a page method would write the page's `has rows`.
  `jac check` sees neither. Pick names no prop, `has` or render local uses.
- **A name first assigned inside an `if` is block-scoped in the compiled JS**
  and is `ReferenceError` after the branch. Initialise it before the branch.
- **A `has` flag cannot arbitrate a shared Escape.** A Radix dialog flips its
  own open state during the same keydown that reaches a page-level listener, so
  the listener reads the flag as already closed and dismisses its own surface
  too. Ask the DOM instead (`[role=dialog][data-state=open]`).
- **Nothing reachable from a `useEffect` body may `return None`.** React
  skips a cleanup that is `undefined`, but `None` compiles to `null`, which
  it happily calls: the page dies with "w is not a function" on the effect's
  NEXT run, so it hides behind whatever condition takes the early exit and
  `jac check` never sees it. Give an early exit a real no-op cleanup
  (`timer: any = 0;` … `return lambda { if timer { window.clearTimeout(timer);
  }};`). The trap is that this is not only about `return` written inside the
  effect: a ONE-STATEMENT effect lambda compiles to an expression-bodied
  arrow (`useLayoutEffect(lambda { fitZoom(); }, …)` emits `() => fitZoom()`),
  which is transparent to its callee's return value. `fitZoom` is safe today
  only because its own returns are bare; a `return None` added anywhere in a
  function an effect calls turns into that effect's cleanup, with no `return`
  visible at the effect at all.
- **`has` state is a live cell on jac 0.37.** `has fProject` compiles to
  `useJacState(...)` read through `.val`, so a write is visible to the next
  statement, inside helpers and after `await`. Most handlers were written
  for the 0.34.x runtime, where the same field was a `useState` snapshot
  that stayed stale for the rest of the handler; they pass the new value as
  an argument or keep it on a `Ref`, which is still correct and stays.
  Keep the habit of building a new list in a local and assigning once
  rather than appending twice around a walker call.
- **A dependent entry reads the live cell, so an entry write fires it
  twice.** `can with [x] entry` runs on mount and reads `x` through the
  cell; an `entry` that assigns `x` in the same commit is visible to that
  mount run, and the re-render's changed deps run it again (the old log
  page fetched its week twice, #225). A value known at render time is the
  `has` default (the board's `fProject: str = currentProject()`), never an
  entry assignment.
- **Open a dialog from a menu item only once the menu has closed.** The
  menu's exit animation delays its unmount, and the unmount pulls focus out
  of a dialog opened in `onSelect`, so the next keys land on `<body>`.
  Record the ask in `onSelect` and open it from the content's
  `onCloseAutoFocus` in a `setTimeout(0)` (`FilterSets.jac`).
- **A Radix `Select` shows its placeholder only for the value `""`.** A
  sentinel such as `"none"` with no matching item renders an empty
  trigger and no muted styling. Seed `""` for "nothing picked" (project on
  the task sheet and the repo picker); keep a sentinel only where an item
  carries it (the reviewer's "No reviewer").
- **Put a `by llm()` function's rules in the function's own `sem`.** A
  field-level `sem` (`sem Finding.severity = ...`) shaped the answer when
  `review/engine.jac` ran on its own, but not once the same module ran as part
  of the `pr_review` service app: the model ignored the severity definitions
  until they moved into `sem review_file`. Keep field `sem`s too; they cost
  nothing.
- Client-side: `is None` misses `undefined`; `params["id"]`, never `.get()`;
  rebind state rather than mutating.

## Verification

**API gates**: the suite lives in the scratchpad, not the repo; it signs up two
accounts and asserts CRUD plus tenant isolation: cross-account reads return
nothing, and foreign-jid `UpdateTask` / `MoveTask` / `DeleteTask` /
`AssignToProject` / `SaveProject` / `ArchiveMember` are all
no-ops, and every list filter (`project_id`, `assignee_id`, `step_id`,
`task_id`) yields nothing for a foreign id. Paging gates: pages partition
the set with no repeats, `total` is stable across pages, a page past the end
is empty, `page_size` clamps. Re-run something equivalent after touching
walkers or `owned()`. The repo's `tests/smoke/api_gate.py` carries the
tally parity suite: tasks across statuses, projects, members and
categories, some created Done and some moved there, then deletes and a
re-parent, and `TaskCounts`, `BoardSnapshot`, `TaskHistory`, `GetFlowLine`
counts (the board and the flow line per project, summed) and `ListTasks`
totals must equal a brute-force pass over
`ListTasks(scope="all")` each time. Run it after touching a tally write
point or a reader.

**Browser QA**: `neojac browse` drives a browser (`open <url>`, `snapshot`,
`click @e5`, `fill @e3 text`, `errors`, `console`, `network requests`,
`screenshot`). `errors` and `console` keep what earlier pages said, so pass
`--clear` before the step being judged. Assert on rendered text, not just
coordinates: a stale `@eN` ref can produce a phantom pass.

**Docs site** (`docs/`, MkDocs Material, published to GitHub Pages by
`.github/workflows/docs.yml`). The API and data graph reference is generated
from the `.jac` sources by `docs/hooks/jac_docs.py`: a new or renamed walker
needs a `::: walker <Name>` line on its `docs/content/api/` page, or the
strict build fails. Build with `mkdocs build -f docs/mkdocs.yml --strict`.

**CI** (`.github/workflows/ci.yml`) runs on every PR and on pushes to
`main`/`dev`, with the neojac release named by `NEOJAC_VERSION` in the
workflow. The `check` job runs `neojac install`, `neojac check flowline` and
`neojac fmt --check .`. The `serve` job runs twice, on the standard store (a
SQLite file) and on Postgres 17 through the place in `deploy/postgres`: it
builds the program, starts it with `tests/smoke/serve.sh` beside
`tests/smoke/github_stub.py` (a local stand-in for the few GitHub endpoints
the app calls; the App env and `GITHUB_API_BASE` / `GITHUB_WEB_BASE` come
from the workflow, no secrets) and drives it: `tests/smoke/api_gate.py`
(register, sign in, walkers, tally parity, log and history paging, saved
filter sets, the AI settings, a concurrent burst), `webhook_gate.py` (the connect round trip, the back-fill, signed
deliveries queued by the receiver and applied by the drain, three workspaces
kept apart, the scheduled pass), `automation_gate.py` (entry rules and the
label, merge and review triggers), `agents_gate.py` (AI responsibilities,
the runner, a server killed mid review) and `browser_gate.py` (Playwright:
sign up, finish the three-step setup on the Simple template, create a task
and see its row survive a reload, the flow line, roadmap and overview, the
workspace cache, the AI switch, an Ask proposal, then GitHub's install
redirect against the stub with exactly one `CompleteGithubInstall`). Each
gate account names a client address of its own in `X-Gate-Client`, which the
gated server reads (`JAC_TRANSPORT_CLIENT_HEADER`), so the registration limit
counts them apart. **Format with the release CI installs**: the formatter's
output is the release's. `neojac check flowline` checks every module of both
spaces at once, but it does not bundle the site: `neojac build flowline` is
what reports a page that fails in Vite, so build after touching wires or a
page's imports of npm packages.

**Sign-in with Google or GitHub**: see "Accounts and the organization"
above for the variables. `components/auth/SsoButtons` caches what the
server offers (`flowline-sso` in localStorage) and asks again once per tab,
so check a config fix in a new tab.

## Repo conventions

- **`main` is protected**: branch → PR → merge. Direct pushes are rejected for
  everyone, including admins. Merged branches auto-delete.
- **No `Co-Authored-By: Claude` trailers** in commits.
- `PLAN.md` (current working plan) is gitignored; shipped plans are archived in
  `plan-archive/`.
- Product copy must describe what the app actually does. The source design mock
  carries invented testimonials, usage metrics, pricing and integrations
  (Slack/Teams, blocker alerts, a 14-day trial); none of that shipped, and the
  FAQ states the honest "not yet" answers instead.
