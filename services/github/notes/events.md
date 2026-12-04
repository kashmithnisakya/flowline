# events

GitHub webhook receiver and its drain. A delivery is for no signed-in
caller, so the receiver has `root.shared` and no workspace's graph: it only
queues the delivery in the shared index. DrainGithubEvents applies it in the
workspace's own session, and so does every SyncGithub call, before it touches
GitHub.

## MAX_BODY_BYTES

The largest delivery read, 2 MiB.

## signed

Whether `signature` (the X-Hub-Signature-256 header) is the HMAC-SHA256 of
the body under the App's webhook secret. jac-scale's runtime checked this
before the walker ran; neojac gives a route the request as it came, so the
app checks it. An empty secret refuses every delivery.

## event_kind

The X-GitHub-Event header, or the payload's own shape where a caller sends
none. A review is told before a pull request: a review delivery carries both.

## github_event

One delivery from the App's webhook, served at /webhook/GithubEvent, the
address the GitHub App is configured with. The reply lands in GitHub's
delivery log.

## DrainGithubEvents

Apply the deliveries queued for this workspace, oldest first, without
calling GitHub. The board runs it on open through SyncGithub; this is
the GitHub-free way to run it alone.
