# flowlines

Flow line walkers: the org's step-graph API. One flow line per organization:
the WorkflowSteps box under the caller's root holds the steps and the flow
line's own name and template key. A walker visits the box or the addressed
step and works there; the traversal from the caller's root is the isolation.
NO cycle guard: loops are the point; only self-loops are refused.

## restatus_tasks

A step's kind IS the semantics every other part of the app reads, through
each task's `status`. Re-point the tasks sitting on this step whenever the
kind changes, or "done" work would keep reporting as "In Progress" to
insights, the digest and the assistant. Only the mismatched rows load.

## flow_pool

The tasks the flow line counts and lists: one project's working set (open
plus Done reached in the last `done_days`), the board's scope. An empty
`project_id` is the default project, as on the board; a foreign or
unknown id is nothing.

## landing_step

Where a task lands: its own step when that step still exists, else the
first step whose kind matches its legacy status. One rule for the board,
the counts and the per-step panel.

## MAX_COORD

Canvas bound in px. Positions come straight off the wire, so this is what
keeps a crafted request from breaking the workspace: NaN and ±Infinity fail
the range test and land at the origin (a stored inf would serialize as the
bare token `Infinity`, which JSON.parse rejects on every later read).

## transition

One stored transition. A trigger outside TRANSITION_TRIGGERS is none; the
GitHub label is the arrow's whatever its trigger (a "label" trigger waits
for it), capped at GitHub's 50 characters, and only a label can be kept.

## GetFlowLineMeta.reports

Read-only: a GET must not write, so a workspace with no box yet
reports the defaults without creating one.

## STEP_TITLES

How many titles a step carries beside its count: what a node shows at
the flow line's closest zoom.

## read_flow_line

The steps in order, each counting the tasks it holds when `with_counts`
and carrying the first STEP_TITLES titles in the panel's order. Declared
a pure read (the stamps are on a view, not a node) so the browser caches
GetFlowLine; a write anywhere invalidates it.

The one-time tally fill lives here, not in the walker: a call the
effect pass cannot classify would cost the reader its cache verdict.

Count into plain maps first, then stamp the views: mutating a
view through a dict lookup is more than the checker can follow.

The working set is loaded once for the counts; in the panel's order
(jid, then sort_order, as ListStepTasks pages it) the first titles
per landing step are the panel's first rows, with no query per step.

## GetFlowLine.project_id

The org's steps, each carrying how much work sits on it; `project_id`
narrows the count. Computed here so the placement rule (step first, then
the legacy status fallback) has one implementation for board and view.
The count is over the working set (`done_days`, as on the board), so
only that is loaded. `with_counts=False` skips the walk: the board
counts the rows it already holds, so its 60 s poll need not pay for it.

## ListStepTasks.step_id

One page of the work sitting on one step, for the panel the flow line
view opens. Placement reuses GetFlowLine's rule over the same working
set (`done_days`) so list and count never disagree; the walk touches
node fields only and the page alone is hydrated. `total` is the whole
step, so the header can keep counting.

## ListStepTasks.gather

jid first, then the real key: sorts are stable, so equal
sort_orders keep one order across pages instead of swapping.

## ApplyTemplate.template_key

Seed the org's flow line from one template, atomically. Idempotent by
refusal: with any step already present the existing flow line is reported
instead, so a double-click cannot overlay two flow lines.

## ApplyTemplate.apply

Typed locals first: the checker will not subscript a nested `any`.

Parallel lists, so templates without wording or tags keep working.

Remember which template this was. Scratch flow lines never come
through here and keep the default "".

Seed the template's roles as Role nodes, editable org data from
here on. Get-or-create by name, so a role the org already made
keeps whatever it says.

## find_step.step_id

Lookup base: resolve the jid once, verify org parentage, then visit.
MoveStep and DeleteStep subclass this; walkers needing Root entry repeat
the resolve + isinstance + owned triple. Resolution is NOT authorization.

## SaveStep.step_id

Empty step_id creates; otherwise updates the addressed one. Update is
partial on purpose (empty means keep): the inspector edits one field at a
time and must not blank the others.

## SaveStep.owner

Empty means "keep", like every field here; a space clears it.

## SaveStep.start

Clamp before anything else: the response envelope echoes these
fields, so a non-finite float would 500 the request even when the
stored value is clean.

## MoveStep.x

Persist the designer position after a drag, fired on mouse-up.

## MoveStep.move

Clamp the walker's own fields too, not just what is stored: the
response envelope echoes them, and a non-finite float there is not
JSON-encodable, so the request would 500 even with clean data.

## SetStepRules.needs_due_date

The step's entry rules, both sent every time: a task lands here only
with a due date (`needs_due_date`) and a linked PR (`needs_pr`). Tasks
already sitting here stay; the rules gate the next move in.

## DeleteStep.reports

Removes the step and every transition into it (its own go with it);
any task on it falls back to its status. Refuses to remove the LAST start
or done step: an org with no way in or out has a board work cannot leave.

## DeleteStep.remove

`here` is the step; `root` is the caller's own root.

Tasks keep their status, so they land by kind rather than vanishing
into whichever column happens to be first.

An id in a field does not die with its node the way an edge did.

## DeleteFlowLine.reports

Removes every step and transition so the flow line can be designed again.
Walks the caller's own root (no jid input, nothing to owned()-check).
Tasks fall back to their status as after DeleteStep; name and roles stay;
the template marker is cleared so a scratch redo does not report it.

## LinkTransition.from_id

Draw a transition from_id -> to_id, both ends owned-checked. Loops and
branches are legal; a self-loop is refused and a duplicate reports success.

## LinkTransition.label

What has to be true to cross. Optional.

## LinkTransition.carries

"issue" or "pr" (CARRY_KINDS); anything else is stored as untagged.

## LinkTransition.trigger

What moves a task across on its own (TRANSITION_TRIGGERS), and the
arrow's GitHub label (what a "label" trigger waits for).

## LinkTransition.link

`here` is the source step; the target was owned-checked above.

Re-drawing an arrow is how its label gets edited: a non-empty
label, tag or trigger replaces the stored one, an empty one keeps it.

## LabelTransition.from_id

Set or clear what has to be true to cross an existing transition, and
what it carries and what moves a task across on its own. Unlike
LinkTransition, empty here means CLEAR, the only way to take the wording,
the trigger or the GitHub label off an arrow without deleting it. The
editor saves every field together, so all are always sent.

## LabelTransition.keep_label

Leave the GitHub label on once the task moves past this arrow's step.

## LabelTransition.relabel

`here` is the source step; the target was owned-checked above.

A label trigger with no label to wait for would never fire.

## UnlinkTransition.unlink

`here` is the source step; the target was owned-checked above.
