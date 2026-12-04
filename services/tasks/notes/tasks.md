# tasks

Task walkers: the kanban board API.

The legacy status a step stands for. Every move writes both, so the rest of
the app keeps reading `status` and never has to know about steps.

-------------------------------------------------------------------- tasks

---------------------------------------------------------------- checklist

## handoff_target

The step's owner role is a hand-off: moving a task onto a step hands it to
whoever holds that role ON THE TASK'S PROJECT. Returns that one member, or
an empty list when the answer is ambiguous: no owner, "anyone", no project,
or any count of holders but one. The caller leaves assignees alone on empty.

## landing_tail

What a move onto a step does beyond the step: the step's owner takes the
task (`handed`, from handoff_target), a move across Done writes the issue
state back, the arrow crossed writes its GitHub labels (not `moved_by`, the
label that moved it), and the step's AI responsibilities are queued.

## land_on_step

Move `t` to the end of `step`'s column as a drag there would, and log why.
`peaks` keeps each column's top per step id across one pass: a pushed
query does not see this request's writes, so two landings would tie.

## follow_trigger

A GitHub fact the flow line can act on: follow the first transition out
of the task's step whose trigger is `trigger` (for "label", one waiting
for a label in `added`). A target whose entry rule turns the task away
keeps it where it is, and the log says why. True when the task moved.

## title_rank

How well a title matches a search: exact, then prefix, then anywhere. Lower
ranks first, so the assistant's exact title always lands on page 1.

## needs_attention

The needs-attention rule: an open task that is Blocked or already past due.

## order_attention

Blocked first, then soonest due date; undated last. Callers sort by jid
first, so ties stay deterministic across two requests.

## PRIORITY_RANK

A date no done_at reaches: the done scope is Done before it.

## column_rank

A task's board column as a number, by the board's placement rule: its own
step, else the status itself (no flow line), else the first column of its
status's kind. `rank` and `kind_rank` come from column_ranks.

## column_ranks

The board's column keys in order (canvas x, ties by sort_order; without a
flow line the columns are STATUSES) with each key's rank and each kind's
first column, for column_rank.

## sort_tasks

The table view's user-chosen column sort, over node fields only so it runs
on the full match set before paging. Priority sorts by urgency; step sorts
in board column order, cards in board order within a column; undated tasks
sort last on the due column. The jid pass keeps ties deterministic.

## ListTasks.scope

One page of tasks. `scope` picks the working set the board renders
("working": open plus Done reached in the last `done_days`), the history
behind its "+N older" ("older": Done before that cutoff, newest first),
every Done task ("done"), what the Overview calls needs-attention
(blocked first, then most overdue) ("attention"), or everything ("all").
A history scope with no title search or tag filter pages in the store
(services/tasks/history.jac): scope, filters and sort become the query,
so a page loads its own rows. The live scopes, and a search or tag
filter, page their loaded pool. `older` on an unfiltered working page
counts the Done rows the cutoff left out, from the project tallies. Every
ordering ends in the jid so two rows that tie on the sort key cannot
swap between one page and the next.

## ListTasks.tag

A tag the task must carry; "estimated" is "" (any), "yes" (has an
estimate) or "no" (unestimated).

## ListTasks.priority

A priority, and a board column (a step jid, or a status when the
workspace has no flow line), each "" for any.

## ListTasks.sort

The table view's column sort; empty keeps the scope's own order.

## ListTasks.start

A project filter visits that project and pages its own children;
otherwise the page is built over every project from the root. Keys
filled in this request are invisible to a pushed query until the next
one, so that request pages what ensure_keys loaded.

## ListTasks.store_page

A history scope without a title search or a tag filter, paged in the
store: its rows, and its total from the tallies or from counts in the
store. Anything else answers None and pages the loaded pool.

Every column together is the whole query, so only a column filter
counts its parts; with no filter the tallies answer.

## ListTasks.history_base

Where the store's query starts and what every row must meet: the
scope and the filters. An assignee starts from the member, back over
AssignedTo; a foreign or unknown one, or no projects box, is None.

## ListTasks.store_order

The table's column sort, else the scope's own order: newest update
first for the Done history, board order for everything.

## ListTasks.narrowed

Any filter besides a project visit, which the tallies already answer.

## ListTasks.history_total

The scope's size from the tallies: every task, every Done task, or the
Done tasks less a count in the store of those reached since the cutoff.

## ListTasks.pool_of

The rows a scope pages over, from the pushed readers: the working set
or the open tasks for the live scopes, the Done history or everything
for the history scopes, narrowed by the category when one is set.
`projects` is the visited project, or empty for the whole workspace.

## ListTasks.page_of

Filter and sort on node fields over the pool, hydrate the page.

A column filter places each row by the board's rule.

`older` is only filled on an unfiltered working page (the board
asks the "older" scope itself once a filter is on): the Done
tally less the Done rows the cutoff kept, no history loaded.

Sorts are stable, so the jid pass underneath every other pass is
what makes ties deterministic across two requests: without it a
row can sit on page 1 for one call and page 2 for the next.

An explicit column sort wins over the scope default and the
search rank: the table user asked for this order.

## ListTasks.scope_size

The scope's count with no filter on: the pool when it is the whole
scope, else a tally, or one more pushed read for the live scopes (a
project or category filter narrowed the pool in the query).

## ListTasks.assigned_to

The assignee filter, read off the rows' link field. A foreign or
unknown id matches nothing.

## week_of

The Monday of the week the Overview's window ends in: `monday` snapped to
its week, or this week's. The weekly counts are keyed by these Mondays.

## task_totals

Every Overview number. `open` is every open task and `week_done` the Done
tasks since week_of(monday). Done per week is the projects' weekly counts
and the all-time totals their tallies, both kept on write, so the only
Done rows read are this week's (for who finished what).

## TaskCounts.monday

The Overview's numbers over the whole history: open tasks, Done per
week for the four weeks ending in `monday`'s week (from the weekly
counts), and total/done per project (from the tallies).

## TaskHistory.project_id

The Overview's charts over time: for the `weeks` weeks ending in
`monday`'s week, tasks added and moved to Done per week plus running
scope and done totals. `project_id` narrows it to that project. It reads
the projects' weekly counts, kept on write; what came before the window
is the tallies less the window. A task created already Done counts
nowhere.

## TaskHistory.starts

The window's Mondays, oldest first: the weeks the counts are kept by.

## TaskHistory.history_of

`projects` carry the weekly counts, `totals` is the all-time
[tasks, done, seeded done] over the same projects.

Before the window: everything that ever counted, less the window.

## CreateTask.start

Every task lives under a project. An empty, unknown, foreign or
archived project id creates nothing: the walker never leaves the root.

## CreateTask.create

A step's entry rule holds from the first write: a new task has no
PR, so a step that needs one is never where work starts.

The end of the column: its top card, one bounded query.

## link_assignees

Point the task at exactly these members: the AssignedTo edges and the
link field together. Unknown or foreign ids are skipped, never invented.

## find_task.task_id

Lookup base: resolve the jid once, verify org parentage, then visit.
Every task mutation subclasses this, jobj resolution alone is NOT
authorization.

## UpdateTask.apply

`here` is the task; `root` is the caller's own root.

A change of step meets the target's entry rule with the due date
and PR link this same save writes; a refused step stays put.

Two steps can share a kind, so a new step is a move on its own.

A change of project re-homes the card. An empty, unknown or
foreign id leaves it where it is: a task always has a project.

A move always crosses Done or not; only crossing it writes back.

## GetTask.reports

One task by jid, owner-checked by find_task: the full TaskView, which
is what the task sheet loads when it opens (a list row carries no notes
or checklist items), and a deep link to a card the board's working set
does not hold (older history, a search hit).

## ListTaskTitles.done_days

The working set as id and title only, for the assistant's citations:
the rows and order of ListTasks(scope="working"), at most `limit` (capped
at 500), with nothing else on the wire.

## checklist_rows

A copy of the stored checklist, so a write assigns a new list (the store
sees the field change) and a malformed row from any source is dropped.

## AddChecklistItem.text

Append one item to the task's checklist. Blank text or a full list
(CHECKLIST_MAX) adds nothing; the task view is reported either way.

## SetChecklistItem.item_id

Check, uncheck or rename one item: `done` is "yes", "no" or "" to leave
it, `text` renames when not blank. Checking an item off writes a log
line with the progress; nothing else does.

## RemoveChecklistItem.item_id

Drop one item from the task's checklist; an unknown id removes nothing.

## SetMoveInfo.reviewer_id

The move handoff, all fields optional. Review gets a reviewer, an
ETA and a PR link; Blocked and Changes Requested get a note. Partial
by design; anything left empty stays untouched.

## SetMoveInfo.apply

Prepend, never replace: notes is the task's description (or an
imported issue body). Newest-first keeps the blocked card's
excerpt leading with the reason. Same-line resubmits are no-ops.

## MoveTask.status

The drag-drop / arrow-move endpoint. Server-authoritative: a move
appends to the end of the target column, unless `before_id`/`after_id`
asks for the spot beside that card there (a stale anchor appends). A
positioned drop in the card's own column is a pure reorder: no status
write, no hand-off, no log row, no updated_at bump. `step_id` is the
flow line column and its mapped status is written too; without it, the
legacy status-only move.

## MoveTask.move

`here` is the task; `root` is the caller's own root.

Read before step_id is rewritten below: a positioned drop in the
card's own column stays a reorder for the writes further down.

Who the move hands the task to: one member, or empty. A list, not
an Optional: the checker does not narrow `Member | None` through
`if`, so the connect and the `.name` read would not type.

An unknown or foreign step id is a no-op, not a silent move to
a blank column.

Only a CHANGE of step is a hand-off, and only a change meets
the step's entry rule. Re-dropping a card in its own column (a
reorder) must not reassign it.

The log names the step itself; status_for_step checked it.

A status-only move (the assistant, a merged PR, an org with no
flow line) must drop whatever step the task was on, or the board
keeps drawing it in the old column while the status says
otherwise.

A hand-off replaces the assignees: the card changes hands, it does
not gain a hand. The tail names who it went to and any write-back
a move across Done made, on the move's own log line.

## MoveTask.landing_sort

The landing sort: the midpoint beside a valid anchor, the end of the
column otherwise. Each read is one bounded query on the landing
column; only two neighbours too close for a float midpoint load the
whole column, to re-spread it at 1024 with the card in its slot.

## MoveTask.in_column

The landing column is the step when the move names one, else the
legacy column: the status with no step.

## MoveTask.others

The rows without the moving card, whichever column it came from.
