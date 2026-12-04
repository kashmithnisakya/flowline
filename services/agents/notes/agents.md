# agents

AI responsibility walkers: a role's responsibilities, the workspace's AI
switch and a task's runs. A responsibility hangs under its role and a run
under the AgentRuns box, so every jid-addressed write resolves the row and
checks owned() first. A retry or a cancel moves the run's own status; the
runner (#280) is what calls the review service.

## MODEL_NAME_MAX

How far back "needs a look" reaches on the AI page.

## settings_problem

Why these settings cannot be saved, as a refusal, or {} when they can.

## kept_steps

The step ids worth keeping: each one an existing step of this workspace,
once. A foreign or unknown id is dropped rather than refused.

## ListResponsibilities.reports

The workspace's AI switch and every role's responsibilities.

## SetAiEnabled.enabled

Turn the workspace's AI on or off. Off stops new runs from being
queued; runs already queued are left to the queue.

## SaveResponsibility.responsibility_id

Create or update a role's responsibility. An empty responsibility_id
saves the role's responsibility with this key, made if it has none, so a
role holds one of each. `on_steps` keeps the workspace's own step ids.

## DeleteResponsibility.responsibility_id

Delete one responsibility. Its past runs stay, as history.

## ListRuns.task_id

One task's runs, newest first. A task holds a few (one per review of a
commit), so the list is whole.

## attention_runs

The runs that want a person's eye: failed, or sent back, lately.

## ListAgentRuns.attention

The workspace's runs, newest first, a page at a time, for the AI page.
`attention` narrows it to what failed or asked for changes in the last two
weeks. A deleted task keeps its runs, with an empty title.

## find_run.run_id

Lookup base: resolve the jid once, verify the workspace owns it, then
visit. Resolution is NOT authorization.

## settle_run_task

Settle the run's task after a retry or a cancel moved the run.

## RetryRun.retry

Queue a run that failed, was skipped or was cancelled again. Refused
while the workspace's AI is off.

## CancelRun.cancel

Cancel a run that is queued or running. Nothing is posted for it.

## CheckReviewService.reports

Whether the PR review service answers, and how fast. A service that is
down or still starting reports `ok: false`; the reason goes to the log.
