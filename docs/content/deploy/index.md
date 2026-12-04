# Deploy

flowline deploys as a Kubernetes application rendered by the Jac runtime
itself. The supported path is jachammer, which runs that render for you on a
managed cluster with Postgres provisioned.
{ .fl-lede }

!!! warning "This section describes the jaclang deployment"

    flowline now builds with neojac, and the deploy pages have not been
    carried over. The Kubernetes application, the gateway, the worker counts
    and the jachammer commands below belong to the earlier deployment, which
    ran the app on jaclang.

    What is verified for neojac: the app is one program, built with
    `neojac build flowline --place deploy/postgres`, configured by environment
    variables ([Configuration](../get-started/configuration.md)) and run
    beside Postgres 17
    ([Run on Postgres](../get-started/run-locally.md#run-on-postgres)). neojac
    has a hosting command of its own, `neojac launch`; it has not been tried
    with flowline.

## What gets deployed

```mermaid
flowchart LR
    user["Browser"] --> alb["Load balancer<br/>vanity domain"]
    gh["GitHub"] --> alb
    alb --> gw["Gateway pods<br/><small>1 to 2 replicas</small>"]
    gw --> app["App pods<br/><small>2 to 6 replicas, 2 workers each</small>"]
    app --> pg[("Postgres")]
```

| Piece | Comes from |
| --- | --- |
| App pods | `[project]` in `jac.toml`, sized by `[scale.kubernetes]`, `[serve.workers]` processes each, serving the client bundle and the walker API |
| Gateway pods | `[scale.gateway]`, proxying requests to the app with a 120 second forward timeout |
| Postgres | Provisioned by the platform; both the graph and the docs store live there |
| Monitoring | Off. jachammer refuses a deploy that runs its own Prometheus and Grafana, and the same `[scale.monitoring]` switch gates `/metrics`; see [Operations](operations.md) |
| Secrets | The project's environment variables, applied as a Kubernetes Secret |

The platform hands every deploy to the Jac release pinned in `jac.toml`
(`{{ jac_version }}`), which renders the manifests and builds the client
bundle. What runs in production is decided by that pin, not by the `jac` on
your machine.

## Choose a path

<div class="grid cards" markdown>

-   :material-hammer-wrench:{ .lg .middle } **[Deploy with jachammer](jachammer.md)**

    ---

    `jachammer deploy` from the repo: preview URLs, production with a vanity
    domain, environment variables, rollbacks and CI tokens.

-   :material-kubernetes:{ .lg .middle } **Your own cluster**

    ---

    `jac scale deploy main.jac` targets the current Kubernetes context. Render
    and review the manifests first with
    `jac scale deploy --dry-run --show-yaml main.jac`.

</div>

## Environments

| Environment | URL | jachammer project |
| --- | --- | --- |
| Production | <https://flowline.jachammer.app> | `Flowline`, production slot |
| Development | <https://flowline-dev.jachammer.app> | `Dev Flowline`, production slot |

The CLI deploys whatever is checked out, so deploy each environment from its
branch: `dev` for development, `main` for production.

## Before every production deploy

- [ ] CI is green on the commit: format, lint, type check, and the serve job
      (deploy dry run, API, webhook and browser gates)
- [ ] `jac.toml` declares the web app as `[apps.flowline]` with
      `entry-point = "main"` and the review service as `[apps.pr_review]`
- [ ] The project's environment has every variable in
      [Production configuration](production.md#environment), including
      `GITHUB_APP_WEBHOOK_SECRET` and `JAC_BRIDGE_TOKEN` (set before the
      deploy that first ships the review service)
- [ ] The SSO callbacks and the GitHub App's URLs point at this deployment's
      `HOST`
- [ ] A Jac version bump was exercised on dev with real walker calls first
      ([Operations](operations.md#upgrading-jac-on-a-live-deployment))
