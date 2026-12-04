# events

GitHub webhook receiver and its drain. The runtime's github signature
scheme verifies a delivery before GithubEvent exists and runs it as the
system identity, which can neither read nor write a workspace's graph (jobj
is owner-gated), so the receiver only queues the delivery in the shared docs
store. DrainGithubEvents applies it in the workspace's own session, and so
does every SyncGithub call, before it touches GitHub.

## GithubEvent.event

One delivery from the App's webhook. `event` and `delivery` come from
the X-GitHub-Event and X-GitHub-Delivery headers, the rest are the
payload's top-level keys. The report lands in GitHub's delivery log.

## GithubEvent.event_kind

Before pull_request: a review delivery carries both.

## DrainGithubEvents.reports

Apply the deliveries queued for this workspace, oldest first, without
calling GitHub. The board runs it on open through SyncGithub; this is
the GitHub-free way to run it alone.
