# Production configuration

What a production deployment needs set, and the `jac.toml` rules that each
cost a broken deploy to learn.
{ .fl-lede }

!!! warning "This page describes the jaclang deployment"

    flowline now builds with neojac, and this page has not been carried over.
    The variables below are the earlier deployment's (several, such as `HOST`,
    `JAC_BRIDGE_TOKEN` and `JAC_SERVE_WORKERS`, are read by nothing in a
    neojac build), and the `jac.toml` tables it explains (`[serve]`,
    `[scale]`, `[placement]`) no longer exist. The variables a neojac build
    reads are on [Configuration](../get-started/configuration.md).

    What is verified for neojac: the app is one program, built with
    `neojac build flowline --place deploy/postgres`, configured by environment
    variables ([Configuration](../get-started/configuration.md)) and run
    beside Postgres 17
    ([Run on Postgres](../get-started/run-locally.md#run-on-postgres)). neojac
    has a hosting command of its own, `neojac launch`; it has not been tried
    with flowline.

## Environment

Set these on the jachammer project (`jachammer env add KEY=VALUE`) or in your
cluster's Secret.

| Variable | Required | Notes |
| --- | --- | --- |
| `HOST` | Yes | The public origin **with scheme**, for example `https://flowline.jachammer.app`. SSO redirects, `/auth/callback` and the link preview image URL are built from it. The sign-in page finds its providers through that redirect, so a `HOST` that is not the served origin hides both sign-in buttons. |
| `GITHUB_APP_WEBHOOK_SECRET` | Yes | The pods refuse to boot without it. Must equal the GitHub App's webhook secret. |
| `OPENAI_API_KEY` | For the assistant | Without it the assistant reports "not available". |
| `LLM_MODEL` | No | Defaults to `gpt-4o-mini`. |
| `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET` | For Google sign-in | Register `<HOST>/sso/google/callback`. |
| `GITHUB_CLIENT_ID`, `GITHUB_CLIENT_SECRET` | For GitHub sign-in | Register `<HOST>/sso/github/callback`. |
| `GITHUB_APP_ID`, `GITHUB_APP_SLUG`, `GITHUB_APP_CLIENT_ID`, `GITHUB_APP_CLIENT_SECRET`, `GITHUB_APP_PRIVATE_KEY` | For the GitHub integration | A GitHub App per environment is simplest: its callback, setup and webhook URLs all name one `HOST`. |
| `GRAFANA_ADMIN_PASSWORD` | With monitoring | Otherwise Grafana keeps a well-known default password. |
| `JAC_BRIDGE_TOKEN` | Yes | Any long random string (`openssl rand -hex 32`). The web app's calls to the PR review service carry it; without it they are refused with `401`. Set it before the deploy that ships it. |
| `FLOWLINE_SECRETS_KEY` | For AI agents | Any long random string (`openssl rand -hex 32`), the same on every pod and never changed afterwards. It seals each workspace's own model key before it is stored. Empty, the Models and keys page cannot save a key; changed, saved keys cannot be opened and must be saved again. |

!!! warning "One GitHub App per environment"

    The App's **Callback URL**, **Setup URL** and **Webhook URL** each hold one
    origin. Give dev and production separate Apps (and separate webhook
    secrets), or deliveries for one environment land on the other.

## Rules that keep deploys healthy

Two apps: the web app and the PR review service
:   `jac.toml` declares `[apps.flowline]` (`kind = "web-app"`) and
    `[apps.pr_review]` (`kind = "service"`), so a deploy runs three
    Deployments: the gateway, `flowline` and `pr-review`. The review service
    has its own sizing under `[apps.pr_review.scale]`. Locally a plain
    `jac run` loads it into the web app's process; `jac run flowline --fleet`
    runs it as its own process, the way a deploy does.

`JAC_BRIDGE_TOKEN` before the first deploy that ships it
:   The web app signs its calls to the review service with this token when no
    user is behind them (the scheduled runner). A pod reads it once, at
    start, so set it before deploying, and on a change deploy new source:
    a redeploy of unchanged source keeps the running pods and their old value.

`entry-point = "main"`
:   The dotted module name, now on `[apps.flowline]`. Jac 0.37.12+ refuses
    `"main.jac"`.

`[serve.workers] count = "2"`
:   Becomes `JAC_SERVE_WORKERS=2` on the app pod and the gateway pod. Keep it
    equal to the cores in `cpu_limit`. Never write `"auto"`: it resolves on the
    machine running the deploy, not in the pod (a laptop renders 10).

`[placement] default = "server"`
:   At the `"native"` default, the client build compiles pure `constants.jac`
    to wasm and the browser reads `STATUSES` through lazy stubs, so the board
    crashes on the deployed bundle only. Verify placement changes with
    `jac build --as client main.jac`.

## Sizing

```toml title="jac.toml"
[serve.workers]
count = "2"

[scale.kubernetes]
cpu_request = "1000m"
cpu_limit = "2000m"
memory_request = "4Gi"
memory_limit = "6Gi"
min_replicas = 2
max_replicas = 6
cpu_utilization_target = 70

[scale.gateway]
http_forward_timeout = 120.0
cpu_request = "100m"
memory_request = "1Gi"
memory_limit = "2Gi"

[scale.gateway.hpa]
min = 1
max = 2
```

| Setting | Why this value |
| --- | --- |
| `memory_request = "4Gi"` | Every HPA the runtime renders also scales on memory at 80% of the request, and memory does not spread across replicas. One worker idles around 2.4 GiB, so a request below the two-worker footprint pins the deployment at `max_replicas` with no load. |
| `cpu_limit = "2000m"` | Two worker processes, each able to use a core. |
| `[scale.gateway.hpa]` | Without it the gateway inherits the app's 2 to 6 bounds (four idle gateway pods on dev). The gateway only proxies. |
| Gateway `memory_request = "1Gi"` | `[serve.workers]` gives the gateway two processes too, and a 512 MiB request made its memory metric scale it out. |
| `http_forward_timeout = 120.0` | Long calls (a first GitHub back-fill) outlast the default 30 seconds and surface as `503 transport_error`. |
| `k8s_metrics_enabled = false`, `[scale.gateway.logs] enabled = false` | Each adds a per-node DaemonSet (node-exporter, Alloy) on the shared cluster, and Alloy reads every namespace's logs. |

## Render before you ship

The dry run renders the manifests locally with the pinned runtime. It needs a
placeholder RWX storage class, which a real deploy satisfies on the platform,
so add it to a scratch copy only:

```bash
cp jac.toml /tmp/jac.toml.orig
python3 - <<'PY'
s = open("jac.toml").read()
s = s.replace("[scale.kubernetes]\n", '[scale.kubernetes]\nbundle_storage_class = "placeholder"\n', 1)
open("jac.toml", "w").write(s)
PY
jac scale deploy --dry-run --show-yaml main.jac > manifests.yaml
mv /tmp/jac.toml.orig jac.toml
python3 tests/smoke/deploy_gate.py manifests.yaml
```

`tests/smoke/deploy_gate.py` is what CI runs: it asserts the manifests build a
client bundle, run two workers, and keep the gateway inside its bounds.

## Data safety

- **Archetypes never move.** A node's identity includes its module path, so
  relocating a declaration out of `models.jac` orphans every stored row. Add
  fields with defaults instead; old rows read the default.
- **Changing a Jac release changes the store's reader.** Bump the pin on dev
  first and verify with real walker calls. See
  [Operations](operations.md#upgrading-jac-on-a-live-deployment).
