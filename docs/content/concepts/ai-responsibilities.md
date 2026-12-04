# AI responsibilities

A role can hand part of its work to an AI model. Code review is the first
such responsibility: when a task lands on one of the role's steps, the
linked pull request is reviewed and the review is posted on GitHub. Runs are
jobs in the workspace's own graph, and the review engine (`review/`) does the
model calls, each review on a thread of its own.
{ .fl-lede }

```mermaid
flowchart LR
    move["A move lands the task<br/>on the role's step"]
    run[("AgentRun<br/><small>queued</small>")]
    idx[("ai_queue")]
    runner["run_ai_reviews<br/><small>scheduled, every 30 s</small>"]
    svc["Review engine<br/><small>review/, a thread per run</small>"]
    gh["GitHub"]
    llm["Model provider"]

    move --> run
    move -- "note the workspace" --> idx
    runner -- "workspaces with work" --> idx
    runner -- "claim, under a lease" --> run
    runner -- "review_pr(token, PR, intent, instructions)" --> svc
    svc -- "read the diff, post the review" --> gh
    svc -- "one call per file" --> llm
    runner -- "result, log line, maybe send back" --> run
```

## Responsibilities belong to roles

A step's owner is a role (see [Flow lines](flow-lines.md)), and a role's
responsibilities run when a task lands on a step it owns. A responsibility
can be kept to some of the role's steps (`on_steps`); with none listed, it
runs on all of them. Each one carries:

| Setting | Meaning |
| --- | --- |
| Instructions | What the team wants checked, up to 2,000 characters, sent with every review. |
| Mode | **Comment** posts the review and leaves the task where it is. **Request changes** posts a review with a blocking finding as `REQUEST_CHANGES` and sends the task back along its step's arrow with the `changes_requested` trigger. A step with no such arrow keeps the task and logs why, and the editor says so before you save. |
| Model | The model name, or empty for the server's `LLM_MODEL` (default `gpt-4o-mini`). |
| Enabled | Off keeps the settings and queues nothing. |

The workspace's **AI responsibilities switch** (the AI page, `/ai`) is off by
default, and turning it on asks first. While it is off, nothing is queued and no
pull request leaves the workspace. Ask is separate: see
[What is sent](#what-is-sent-to-the-model).

On the flow line, a step whose owner has responsibilities that run there
carries the AI mark, a dashed ring, and the step's sheet names them.

## When a run is queued

- **A task lands on the step.** Any move queues a run: a drag, the sheet, a
  GitHub trigger. The move's log line says what was queued, or why nothing
  was ("AI is off", "no linked pull request", "daily AI budget reached").
- **New commits arrive** on the pull request while the task waits on that
  step. A run already queued reads the newest commit when it runs, so it is
  not doubled. A run in progress keeps reviewing the commit it started on,
  and the new commit queues behind it.

A task needs a linked pull request: the PR link on the task, or the one the
GitHub sync linked through "Closes #N". At most one run per task and
responsibility is queued at a time.

## What a run does

The runner claims due runs per workspace under a lease, so two instances of
the app never review the same run. Each review is then asked for on a thread
of its own, so no request waits on GitHub or the model, and its answer is
written onto the run by the runner's next pass:

1. Read the pull request. A closed one is skipped, and so is a head commit
   this responsibility has already reviewed.
2. Collect the changed files. Removed, binary, lock, generated and vendored
   files are left out and listed in the review.
3. Review each file's added lines with the model, at most four at a time,
   then write a short summary.
4. Post one GitHub review on the reviewed commit, with inline comments on
   the lines the findings name. If GitHub refuses an inline line, the
   findings go into the review body instead.

The result lands on the run and in the task's log ("AI code review · 2
comments, 1 blocking"). In request-changes mode, the task goes back only if
it is still on the step the run was queued for.

## Runs, retries and failures

| Status | Meaning |
| --- | --- |
| `queued` | Waiting for the runner, or for its backoff after a retryable failure. |
| `running` | Claimed. A claim whose lease lapses (the server that held it stopped) is taken back. |
| `done` | Reviewed and posted. |
| `skipped` | Nothing to do: a closed PR, a commit already reviewed, a responsibility switched off or a task deleted. |
| `failed` | GitHub refused (403: the App lacks *Pull requests: read and write*), GitHub is not connected, or the retries ran out. |
| `cancelled` | Stopped from the task sheet. Nothing is posted for it. |

A GitHub 5xx, a rate limit or a model that did not answer is retried with
backoff, up to three attempts. The task sheet shows the task's newest run, with
the earlier ones a click away: what it found and a link to the review, plus
**Retry** for a failed, skipped or cancelled run and **Cancel** for an open one.
The AI page lists every run in the workspace the same way. The board row's AI
column says **Queued** or **Reviewing** while a run is open, then what the last
review came to.

## Budgets

| Limit | Value |
| --- | --- |
| Runs per workspace per day | 50 |
| Files per review | 60 |
| Changed lines per review | 3,000 |
| Input tokens per review | 200,000 |
| Inline comments per review | 20 |

A pull request over a limit is reviewed up to it, and the review lists
what was left out. A workspace over its daily budget queues nothing more
that day, and the move's log line says so.

## What is sent to the model

Only while the AI switch is on, and only for a task a responsibility runs on:

- the added lines of the pull request's changed files (the diff, never the
  whole repository)
- the task's title and the first line of its notes
- the team's instructions for that responsibility

They go to the model provider the server is set up with, and no pull request
content is written to the logs.

Ask does not depend on the switch. Each time you use it, it sends a summary of
the workspace to the same provider: its counts, blocked, overdue, aging and in-review
tasks, people, projects and recent log lines.

## Where it runs

The review engine is the `review/` modules of the server's own space, so it
runs inside the one program. The runner (`run_ai_reviews` in
`services/agents/runner.jac`) is a scheduled function: a pass only touches the
graph, and each review it claims is asked for on a thread, at most four at a
time. The engine never reads a workspace graph: the runner passes the GitHub
installation token and the model settings with each call. A
responsibility's review is answered by the server's own model
(`OPENAI_API_KEY`); a review an [AI agent](../api/ai-agents.md) asks for uses
the key its workspace saved.
`FLOWLINE_AGENTS_PAUSED=1` stops the runner claiming runs. The walkers are in
the [API reference](../api/agents.md).
