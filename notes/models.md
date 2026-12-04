# models

flowline - persisted graph model and shared helpers. EVERY node/edge/obj
archetype lives HERE and must not move: archetype identity includes the module
path, so relocating a declaration orphans persisted data.

Layout: root ++> Projects ++> Project ++> Task, root ++> Members ++> Member,
root ++> Roles ++> Role, root ++> WorkflowSteps ++> WorkflowStep and
root ++> Logs ++> LogDay ++> LogEntry and root ++> FilterSets ++> FilterSet;
a role's AI responsibilities hang under it (Role ++> Responsibility) and
their runs under root ++> AgentRuns ++> AgentRun; repos and the GitHub
connection hang off the root directly. `owned()` climbs those container edges.

---------------------------------------------------------------- archetypes

------------------------------------------------------------------ layout
One box per kind under the root; the box is the one traversal that yields
every row of that kind. These readers serve the walkers that aggregate
across kinds from the root; a box-scoped walker visits its box instead.
Two overlapping first writes can leave two boxes, so readers merge every
box and writers take the first.

------------------------------------------------------------- task readers
Every predicate below is pushed into the store's query, so a reader loads
only the rows it returns. The working set (open plus recently Done) is what
the pages render; the whole history is loaded only by the explicit history
scopes of ListTasks (all_tasks, done_tasks, done_before) and by the
one-off ensure_tallies. `since` and `cutoff` are ISO days compared as
text against the full stamp, which is the same test as done_day >= day.

------------------------------------------------------------ task tallies

## resolve

jobj raises on a malformed/unknown anchor id — a stale client jid must
no-op the walker, not 500 the request.

## on_attached

v3 hook: when multi-PM orgs land, grant `fresh` to every collaborating
root here. Deliberately a no-op while one account == one organization.

## valid_full_name

"org/repo" and nothing else: repo names land in api.github.com paths, so
`..`, `?` or `#` could redirect a request. Pure string work, so it lives
here rather than in the Python-importing helpers, shared by storage and API.

## is_container

The nodes a row may sit under on its way to the root: the boxes, a
task's project, a log entry's day and a responsibility's role.

## owned

Does this node belong to the caller's root? Climbs container edges, at
most three hops (task, project, Projects box; responsibility, role, Roles
box); typed in-edges never lead
to a container, so they drop out. jobj/jid resolution is NOT authorization:
every jid-addressed mutation calls this first. "My root" is the tenant line.

## Project.created_at

When it was made (SaveProject stamps it); the board and the flow
line open on the earliest. Empty on a project from before the
stamp, which sorts first, by name.

## Project.task_total

All-time tallies kept on every task write, so no count loads the
history. `seeded_done_total` is the Done tasks created already
Done (history, not throughput). An empty `tallies_at` means never
set: ensure_tallies fills them from one full load and stamps it.

## Project.week_added

The Overview's history, kept on the same writes: tasks added and
moved to Done per week, keyed by the week's Monday (history_days).
An empty `history_at` means not counted yet; ensure_history fills it.

## Project.keys_at

When its tasks' sort keys (Task.keep_keys) were last filled; empty
means never, and ensure_keys fills them from one full load.

## Member

Roles are HasRole edges to Role nodes, never names on the member.

## Member.color

A manager-picked avatar colour (a step colour key). Empty falls
back to the hue hashed from the name, so existing members keep
the colour they already show.

## Member.full_name

The display name; the log and every view show this.

## Repo.auto_sync

Auto-file new issues onto the entry step on every GitHub sync.
The cursor is the newest `updated_at` seen, so each sync asks
GitHub only for what changed since; empty means backfill.

## Repo.auto_done

Merged PR moves the linked card to the done step on sync.

## Repo.auto_close

The reverse direction: a card landing on Done closes its issue,
and one leaving Done reopens it.

## Repo.label_sync

A move across an arrow with a GitHub label adds that label to the
issue or its PR, and leaving the step takes the ones not kept off.

## Task.step_id

The board column this task sits in, as a WorkflowStep jid. Empty on
every task written before flow lines existed, and on any task whose
step was deleted; the board falls back to `status` for those, so
this is additive and old rows keep working.

## Task.status

Legacy column AND the semantic signal the rest of the app reads
("Done" is terminal, "Blocked" needs attention). A move keeps it in
step with the step's kind, so insights, GitHub sync and the
assistant never have to learn about steps.

## Task.tags

Free labels beside the single category; GitHub issue labels land
here at import. Additive with a default, so old rows keep working.

## Task.estimate

Effort estimate in the org's own unit (points or hours). 0 means
unestimated; additive with a default, so old rows read as such.

## Task.gh_repo

GitHub identity. issue_link/pr_link stay the human URLs anyone can
paste by hand; these are the machine key the API syncs against.
gh_issue_number == 0 means "not linked to a real issue".

## Task.gh_updated_at

GitHub's updated_at of the newest issue item applied here, kept
monotonic so an older event can never roll a newer one back. The
linked PR is a different object with its own clock, hence two.

## Task.gh_parent_repo

GitHub sub-issue family, stamped by the sync. A parent carries its
summary counts; a child carries its parent's identity. Fields, not
edges: an edge would cost a traversal per row in every list.

## Task.gh_assignees

GitHub's own assignees on the issue, refreshed by every issue
event. The card's assignees are the roster's and stay the
workspace's to set; these say what GitHub thinks.

## Task.gh_labels

GitHub's labels on the issue and on the linked PR, refreshed by the
sync. A label trigger fires on one newly added to either.

## Task.pr_review_state

The linked PR's review conversation: "requested" from a review
request, then the verdict a review submits. Its own clock, because
the PR's updated_at does not move when someone reviews it.

## Task.done_at

When the task last entered Done, "" while it is open. Written only
by set_status; rows from before it read updated_at (done_day).

## Task.checklist

The card's own breakdown: {"id", "text", "done"} in display order.
Written only by the checklist walkers, never by UpdateTask.

## Task.start_date

When work on the task starts; the roadmap draws it to the due date.

## Task.ai_state

"queued" or "running" while an AI run is open on the task, else "".
Kept by the run's write points through settle_ai, so a row shows it.

## Task.ai_queued_at

The stamp of the request that last queued a run here (settle_ai).

## Task.ai_outcome

The last settled review, for the row's chip: "changes", "reviewed",
"failed" or "" (kept by note_ai_outcome where a run settles).

## Task.project_id

The container project's jid and the assignees' jids, kept in step
with the edges at every write point so a list row needs no hop.
The edges stay the truth: `owned` climbs the container edge.

## Task.row_key

The tasks table's sort keys, so the store can order and page the
history: the jid (the tiebreak), title and category as sort_text,
priority as urgency, the due date with undated last (keep_keys).

## Task.keep_keys

Called wherever title, category, priority or due date is written.

## Task.set_status

Every status write goes through here, so `done_at` stays true to the
move into Done (kept while the task stays Done, cleared when it
leaves) and the project's Done tallies move with it.

## Task.to_view

One task's view, hopping its own edges (the structural truth). Fine
for a single task; a list reads the link fields through hydrate_rows.

## Task.row_with

The list row given names the caller already has. The row's field list
lives here once; view_with adds the sheet's fields on top of it.

## Task.view_with

The full view: the row plus notes, the checklist and the GitHub-only
fields. vars() of an obj is exactly its declared fields.

## NOTE_LEAD_MAX

The first line of a task's notes, capped: what a card's overdue reason and
blocked line read (leadNote in TaskCard), so a list row never ships the
rest of a 2,000-character note.

## checklist_counts

[done, total] over a checklist, the way the card counts it.

## LogDay

One day of the log under the Logs box; its entries hang off it. Its
tallies (entries, and entries per person named on them) are kept on write
by note_entry / forget_entry once `tallied`; fill_day sets them for a day
written before they existed, so no count ever loads the entries.

## LogEntry.sort_key

entry_key(): the stamp as digits, then the jid. Unique, so a page of
a day is an ORDER BY plus OFFSET/LIMIT in the store.

## LogEntry.item_count

The issues an import line stands for ("Imported 12 issues from
org/repo", one per day, repo and status); 0 on every other entry.

## GithubConnection

The org's GitHub App installation, singleton per root. It stores an
installation id, NOT a credential: tokens are minted on demand in ghutil.
`pending_state` is the one-shot CSRF nonce for an install round trip;
without it a forged callback could bind someone else's installation here.

## Role

An org-level role definition, seeded by ApplyTemplate and editable on the
Roles tab. A member holds it through a HasRole edge, so a rename or delete
reaches members on its own; a step's `owner` still holds the NAME.

## Responsibility

An AI responsibility a role carries (an AI_RESPONSIBILITIES key), run when a
task enters one of the role's steps. `on_steps` narrows it to some of those
steps by jid ([] means all of them); "" for `model` means the byllm default.

## Agents

The agents' box. An agent is an AI teammate that plays one role.

## Agent

An agent plays the role `role_id` names, wakes when a task lands on one of
`steps` (jids) or on `event`, may use `tools` within `access`, and runs on the
workspace's own model (`model` is "provider:name"). `projects` empty means every
project. `canvas` is the flow the user drew: {"nodes": [...], "edges": [...]}.

## AiProviders

The model accounts' box, also the workspace's token budget: `day_tokens` is
the tokens agents used on the current UTC day ("2026-11-12" -> n).

## AiProvider

One provider account. `secret` is the key sealed with the server's secrets
key; it is never reported, only its last four characters are.

## AgentRun

One run of a responsibility on a task, what the task sheet shows. It names
the task and the responsibility by jid, like a log entry; `run_key` (see
agent_run_key) is unique per task, responsibility and PR head commit.

## AgentRun.step_id

The step the task landed on when the run was queued: a review that
requests changes sends the task back only if it is still there.

## AgentRun.status

An AGENT_RUN_STATUSES value.

## AgentRun.verdict

"comment" or "request_changes", once the review is written.

## AgentRun.error

Why a run failed or was skipped, in words a person can act on.

## AgentRun.attempts

The runner's bookkeeping: tries so far, when the claim on a running
run lapses (a pod that died mid-review), and when a queued run is
due (a retry waits out its backoff).

## WorkflowStep

One step of the org's flow line: a named column with a semantic `kind`
behind the user's label. The kind, not the name, is what the app keys
behaviour on, so renaming never breaks anything. Position is the
designer's canvas placement in px, persisted because it is drawn by hand.

## WorkflowStep.owner

A ROLE, not a person: "domain expert", "model", "whoever raised it".

## WorkflowStep.blurb

One line of what happens here, in the org's own words. Shown on the
card in the Lane view, where it takes the kind row's place.

## WorkflowStep.transitions

Outgoing transitions in draw order, one per target step:
{"to": step jid, "label": what has to be true to cross, "carries":
"issue" | "pr" | "", "trigger": a TRANSITION_TRIGGERS value,
"github_label": the arrow's GitHub label (a "label" trigger waits
for it; crossing the arrow writes it for a label_sync repo),
"keep_label": "yes" to leave it on after the task moves on}.

## WorkflowStep.needs_due_date

Entry rules: no task lands here, by hand or by a trigger, without
a due date or a linked PR.

## WorkflowStep.refusal

Why a task with this due date and PR link may not land here, or ""
when it may.

## Projects

Boxes, one of each per root, made on first write by the *_box helpers.
Every project, member, role and step hangs off its box, never off the root.
The projects' box also lists every category a task carries, kept exact
on write (note_category / forget_category), so no list scans for them.

## WorkflowSteps

The steps' box is also the flow line's own record: its display name and
which template seeded it ("" means drawn from scratch). The Roles tab keys
on the template: one with a `roles` list brings fixed roles.

## WorkflowSteps.arrows_at

When ensure_arrows (services/util.jac) moved this flow line's arrows
to the "github_label" key; "" means not yet.

## AgentRuns

The runs' box is also the workspace's AI switch: off until someone turns
it on, and nothing is queued while it is off.

## AgentRuns.day_counts

Runs queued on the current UTC day ("2026-10-14" -> n), for
AGENT_LIMITS' daily_runs; a new day replaces the old count.

## FilterSets

The board's filters as the account left them (`board`, only the keys set
away from their default in constants.BOARD_FILTERS), the saved set they
came from, and when they were last written ("" means never).

## FilterSet

A named set of filters for one page, stored like FilterSets.board.

## TaskRow.id

What a list renders: the board card, the table row, the roadmap bar,
the step panel and the Overview's queues. Every list walker reports
these; the notes and the checklist items stay on TaskView, which the
task sheet loads with GetTask when it opens.

## TaskRow.note_lead

The first line of the notes (at most NOTE_LEAD_MAX characters):
the card's blocked line and overdue reason.

## TaskRow.checklist_done

How many checklist items are ticked, and how many there are.

## TaskRow.ai_state

"queued" or "running" while an AI run is open on the task, else
what its last settled review came to (Task.ai_outcome).

## TaskView.notes

One task in full: a TaskRow plus the notes, the checklist items and
the GitHub-only fields. GetTask and every task write report this.

## TaskView.refused

Set when a write asked for a step whose entry rule the task fails:
the step stayed, and this says why.

## TaskTitle

A task by id and title, for the assistant's citations: nothing else rides.

## WeeklyHistory

The Overview's charts over time, one entry per week oldest first: `weeks`
holds each Monday, `added` / `finished` count that week, `scope` / `done`
are running totals at the week's end.

## TaskPage

One page of tasks. `total` counts every row that matched the filters, not
just this page, so a caller can say "50 of 1,417" without a second call.

## TaskPage.older

Working scope only: Done rows older than the cutoff, same filters.

## TaskPage.scope_total

The scope's count with no filter on (what `total` would be on an
unfiltered page), so a filtered view says "12 of 210" in one call.

## ProjectTally

The Overview's numbers, computed where the tasks live so the page never
has to load the whole history to count it.

## TaskTotals.done_by_week

Tasks moved to Done per week for the four weeks ending in the given
Monday's week, oldest first (a task created already Done is not).

## TaskTotals.done_by_day

Tasks moved to Done on each day of that Monday's week, Monday first.

## TaskTotals.categories

Every category in use, so a filter built from the working set
alone does not lose the ones only old Done tasks carry.

## MemberDays

One person's entries this week, by roster name (a log row's member_name is
every assignee comma-joined, split server-side): a count per weekday,
Monday first, and the week's total.

## AgentRunLine

One line of the AI page: a run plus the task it ran on. A deleted task
leaves its run as history, with an empty title.

## AgentRunPage

One page of the workspace's runs, and how much of today's budget is used.

## AiSettings

What the Roles editor reads: the switch and every role's responsibilities.

## AgentView.runs

Whether this agent's kind can run yet (a review: read_pr and comment_on_pr).

## ProviderView

What the page learns of a provider account: never the key.

## AiKeys.models

[value, label] of every model a connected provider offers.

## AiKeys.secrets_ready

False when the server has no secrets key, so no key can be saved.

## agent_reviews

An agent that reviews pull requests: it reads one and comments on it.

## responsibility_view

`role_id` saves the hop to the role when the caller already holds it.

## StepView.next_labels

Index-aligned with next_ids, all read off the step's field.

## StepView.task_count

How much work is sitting here, counted per request in GetFlowLine
because it depends on the project filter the caller asked for.

## StepView.task_titles

The first two titles in the step panel's order, filled with the
count, so a close zoom on the flow line needs no request.

## StepView.ai

The AI responsibilities that run when a task lands here, by name.

## GithubConnectionView

What the client is allowed to know about the GitHub link. The connection
node itself is never reported: `report <node>` serializes every field, so
routing it through a view is what keeps internals off the wire.

## GhRepoRow

Live GitHub reads. These are request-scoped projections, never persisted,
so they can change shape freely.

## default_project

The project the board and the flow line open on when none is picked: the
earliest-created active one (created_at, then name, then jid; stable
passes, the last one primary). None when no project is active.

## page_filter_sets

One page's saved sets, the page pushed into the store's query.

## responsibilities_on_step

The enabled responsibilities that run when a task enters this step: those
of the role the step's owner names, kept to the step when `on_steps` lists
any. A role holds a handful, so those two tests run in Python.

## agents_on_step

The enabled review agents that wake when a task of `project_id` enters this
step. An agent's own step list decides, not the step's owner role.

## runs_of_task

A task's runs, newest first. The task filter runs in the store; a task has
a few runs, so the order (queued_at, then jid) is a Python sort.

## run_by_key

The run for one task, responsibility and head commit, if there is one: the
check that keeps a second trigger from queuing the same review twice.

## active_run

A task's queued or running run of one responsibility, if any: the check
that keeps a second move from queuing the same review again.

## settle_ai

Recompute a task's ai_state from its runs. `now` maps a run jid to the
status this request (`stamp`) gave it, and a run queued in this request
counts through ai_queued_at: a pushed query sees neither write yet.

## note_ai_outcome

What a settled run leaves on its task's row. A skip or a cancel has nothing
to say about the code, so it clears the last result rather than keeping it.

## open_run_count

How many of the workspace's runs are queued or running, for the sidebar.

## ai_enabled

Is the workspace's AI switch on? Off when no box was ever made.

## days_between

Log days with `date` in [since, until], ISO strings. The date filter runs
in the store's query, so a week costs the same however long the history.

## day_entries

Rows [start, stop) of a day's entries, newest first. The order and the
slice run in the store, so a page loads its own rows and no others.

## day_task_entries

One task's entries under a day, the filter in the store's query.

## day_import_lines

A day's import lines for one repo: the entries no single task owns.

## task_entries_between

A task's entries between two dates, in one query across the days.

## blocked_lines

A task's Blocked lines between two dates, in one query across the days.

## entry_key

The stamp (else the date) as 20 digits, then the jid. Digits and lowercase
hex sort alike under any collation, so the store and a Python sort agree,
and a stamp with or without microseconds lands in time order.

## entry_people

The people an entry counts for: `member_name` is every assignee joined
with ", ", so a name appears once per mention.

## tally_entry

Move a day's tallies by one entry, in or out. The dict is rebuilt and
assigned, so the write is tracked like any field.

## note_entry

A new entry under its day: key it and count it. Every LogEntry write goes
through here, or the day's pages skip or repeat rows.

## forget_entry

An entry about to be deleted leaves its day's tallies.

## all_tasks

Every task, the whole history: one traversal per project.

## open_tasks

Every open (non-Done) task of every project, one query.

## done_since

Done tasks that reached Done on or after `since`.

## done_before

Done tasks that reached Done before `cutoff`: the board's "+N older"
history. Nothing is older when history is not being trimmed.

## working_tasks

The working set the board renders: open tasks plus the Done tasks that
reached Done since `cutoff` (every Done task when the cutoff is empty).

## project_tasks_in

The same readers for one project, which a project-scoped walker visits.

## done_since_count

How many Done tasks reached Done on or after `since`: len() of the pushed
reference, which reads only those rows (a count in the store once
jaseci-labs/jac#9416 lands).

## tasks_on_step

Rows the flow line walkers rewrite: every task on one step, on any of a
list of steps, or on a step with a status other than the one it maps to.

## done_in_window

The Done tasks whose dates can overlap [lo, hi]: due or start inside the
window, or one on each side of it. The roadmap applies the exact span test.

## LOOKUP_ONE_BY_ONE

GitHub lookups by the machine key, per page of items rather than per
workspace. `numbers` are the issue or PR numbers on the page: a short
list is one query per number; a long one is one query over the numbers'
range, kept to the page in Python. (A pushed `in` list would be one
query, but the pinned formatter mangles `in` inside a filter.)

## tasks_by_pr_link

Tasks whose pr_link is one of `links`, any repo: the numbered ones by the
number the link carries, the unnumbered ones from the small set the sync
has not adopted yet. Exact on the link, so a cross-repo paste still hits.

## unnumbered_pr_links

Hand-pasted PR links not yet adopted by the sync: pr_link set, no number.
Self-shrinking, since adoption writes the number.

## children_of

The children stamped under one GitHub parent issue.

## earliest_synced

The linked task of a repo synced longest ago, one row: where a sync
without a cursor starts for a repo that only holds imported tasks.

## step_column_peak

Board columns for the drag order, each one bounded query: the top cards
of a column (two, so a caller can skip the card being moved), the cards
just below or above a sort position, and the whole column for the rare
re-spread. A step column is `step_id`; the legacy column (no flow line)
is a status with no step.

## status_peak

The highest sort_order among tasks of one status, step or not: where the
GitHub sync appends a filed or auto-moved card.

## sort_text

A text's sort key: lowercase UTF-8 as hex, which orders by code point under
any database collation, the order a Python sort of `text.lower()` gives.

## seeded_done

A Done task created already Done (a closed issue filed by a back-fill, a
task created straight into Done): history, not throughput.

## task_project

The project a task hangs under: the link field when it is filled, else
the container edge (a row ensure_tallies has not touched yet).

## count_task

A task joining (+1) or leaving (-1) a project's tallies, as it stands now.

## history_days

Where a task counts in the Overview's history, as [added day, finished
day], "" where it does not: added the day it was made, unless it was made
already Done; finished the day it reached Done (never before it was made).

## shift_history

Move a task's weekly counts from `before` to `after` (history_days of the
task before and after a write; [] for not counted). Each dict is rebuilt
and assigned, so the write is tracked like any field.

## week_start

The Monday on or before an ISO date, "" for anything else. Plain integer
arithmetic on days since 1970-01-01 (a Thursday), after H. Hinnant's
civil-date algorithms, since this module imports no Python.

## tally_totals

Sums over every project, as [tasks, done, seeded done].

## categories_of

The category list on the first Projects box; sorted for the client.

## forget_category

Drop `said` from the box unless a task other than `except_id` still
carries it: two rows at most are read, never the history.

## rehome_task

Move a task under another project: the container edge IS the project
link, so the link field and both projects' tallies follow it.

## projects_box

Get-or-create, one per kind. A writer visits the box it returns and works
there; a read looks the box up itself so a GET never writes.

## TaskNames

The names a task row shows for its link fields: member and project names
by jid, read once from the two roster-sized lists. No task is loaded.

## TaskNames.ids_of

The assignee ids the roster still knows, in the task's own order.

## TaskNames.named

Comma-joined assignee names for one task, "" when unassigned.

## TaskNames.project_of

Project name for one task, "" when the task is unfiled.

## rows_from

Rows for a page of tasks from names already gathered.

## hydrate_rows

Rows for a page of tasks, gathering the names itself. Use `rows_from`
when the caller already holds a TaskNames.

## step_view

One step's view. `steps` is the whole flow line: incoming ids are read off
the other steps' transitions, and a transition to a step that no longer
exists is left out.

## member_roles

A member's role names, in the roles' own order.
