# service

The PR review service: its own app ([apps.pr_review]), so a deploy gives it
its own pod. The web app awaits its def:prot functions; a call with no user
(the scheduled runner) carries JAC_BRIDGE_TOKEN and runs as `__bridge__`, so
nothing here reads or writes a workspace's graph.

## ReviewOutcome

What a review reports back. `retryable` tells the runner to try again later
rather than fail the run (a GitHub 5xx, a model timeout).

## review_ping

The service is up and answering; what the web app's status check calls.

## review_pr

Review one pull request at its current head with an installation token the
web app minted. `reviewed` lists the head commits this responsibility has
already reviewed on this task, so a commit is reviewed once. `api_key` and
`api_base` are the workspace's own model account, held for this call only.
