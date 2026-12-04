# runs

Queuing a role's AI responsibilities when a task lands on one of its steps.
A queued run is an AgentRun node, written in the move's own commit; the
runner (services/agents/runner.jac) finds the workspace through the
`ai_queue` docs-store index and claims the run.

## unit_key

What a run is recorded under: a responsibility's key, or "code_review" for
an agent (only review agents run yet).

## pr_of

The task's linked pull request as [repo, number], or [] when it has none.
The URL is what people paste; pr_number and gh_repo are what the sync set.

## note_queued

Tell the runner this workspace has queued runs. The row is the root's jid;
the runner drops it once nothing is left to run there.

## queue_responsibilities

Queue every enabled responsibility of the role that owns `step` for `t`.
Returns the move's log-line tail: what was queued, or why nothing was. A
queued run reads the newest commit when it runs, so it is never doubled; a
`fresh_commit` (new commits on the PR) queues behind a running one, which
is reviewing the commit before.
