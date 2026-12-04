# runner

The AI runner: a scheduled function, like the GitHub sync. Each tick it takes
the workspaces the `ai_queue` index names, and for each one, under a lease,
claims due runs in the workspace's own context, awaits the review service
for them outside any transaction, then writes the results back. A result
lands only on the attempt that asked for it, so a run reclaimed after its
lease lapsed never takes a stale answer.

## knob

Seconds from an environment knob, never below `floor`. The gates shorten
them; a deployment keeps the defaults.

## INTERVAL_SECONDS

A claim outlives the longest review the service may take (rpc 300 s).

Retries wait one, four, then twenty times the base.

## in_workspace

Run `body(holder)` inside the workspace's own context and commit, as the
GitHub sync does. A root that no longer exists drops its queue row.

## due_runs

The runs due now: queued ones whose wait is over, and running ones whose
claim lapsed (the pod that held them died), oldest first.

## settle_tasks

Settle ai_state on each task whose runs this request moved.

## has_open

Whether the workspace has a run queued or running. Read before any write of
this request: a pushed query does not see this request's own writes.

## agent_brief

The instructions an agent's review gets: its prompt, then its rules.

## run_mode

How a run may end a review: a responsibility's own mode, or for an agent
"request_changes" only when it holds the move_task tool with write access.

## claim

Claim up to RUNS_PER_TICK due runs and return what the review service needs
for each. A run that cannot start (its task or responsibility is gone,
GitHub is not connected) is settled here.

## send_back

Request-changes mode: a review with a blocking finding sends the task back
along its step's "changes requested" arrow, as a person's review would, but
only while the task is still on the step the run was queued for.

## apply

Write each answer onto its run, if the run is still on that attempt.

One line per settled attempt, and never the PR's content.

## run_workspace

Nothing queued or running any more: the index row can go. A run queued
since will note the workspace again.

## run_ai_reviews

The kill switch: nothing is claimed, and queued runs wait for it to lift.
