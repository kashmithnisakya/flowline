# runner

The AI runner: a scheduled function, like the GitHub sync. A scheduled
function runs on the thread that listens, so a tick only touches the graph:
it writes the answers that have come back onto their runs, then takes the
workspaces the `ai_queue` index names and, for each one under a lease, claims
due runs. The review itself (GitHub and the model) is asked for on a thread
per run, and its answer waits in `answered` for the next tick. A result lands
only on the attempt that asked for it, so a run reclaimed after its lease
lapsed never takes a stale answer.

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

## REVIEWS_AT_ONCE

The reviews this instance has out at once. A workspace is claimed only while
there is room, so a claimed run is asked for at once and its lease is not
spent waiting for a thread.

## asked

The workspaces with reviews out, and how many answers each still owes. The
workspace's lease is held until the last one is applied.

## ask

The installation's token is minted here, on the review's thread, and never
on the tick.

## answer

One review, on a thread of its own: no graph is read or written here.

## settle_answers

Write the answers that have come back, a workspace at a time. Answers whose
write another instance got ahead of are kept for the next tick: `apply`
takes each only once.

## start_workspace

Claim a workspace's due runs and start their reviews. Nothing queued or
running any more: the index row can go. A run queued since will note the
workspace again.

## claim_due

A workspace whose reviews are still out is left alone until they are
applied.

## run_ai_reviews

The kill switch: nothing is claimed, and queued runs wait for it to lift.
