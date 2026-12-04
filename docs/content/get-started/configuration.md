# Configuration

flowline is configured in two places: environment variables for
anything secret or per-deployment, and the project's files (`jac.toml`,
`archwire.jac` and the place in `deploy/postgres`) for everything else.
{ .fl-lede }

## How the environment is read

The server reads its variables from the **process** environment, each one
where it is used. The `.env` file is not read by anything: export it into the
shell before starting the program.

```bash
set -a; . ./.env; set +a
neojac run flowline
```

- Nothing is required. A variable left out or exported empty turns its feature
  off; the table below says what the app does then.
- A secret is never written in `jac.toml`. The settings neojac's own plugins
  take (the model key, the sign-in clients, the database address) are read
  from the environment where the program runs.
- A variable is read by the running program, so a change needs a restart, not
  a rebuild.

## Environment variables

### Where the app is

| Variable | Sets | If missing |
| --- | --- | --- |
| `JAC_FLOWLINE_LISTEN` | The address the app listens on, `host:port` | `127.0.0.1:8000` |
| `JAC_FLOWLINE_DATA` | The directory the app keeps its data in (`graph.db`, `accounts.db`) | `.jac/data/flowline` in the project, as an absolute path fixed at build time |
| `JAC_AUTH_ORIGIN` | Where callers reach the app, with the scheme (`https://flowline.example.com`): what a sign-in provider sends people back to | Google sign-in is not offered; GitHub sign-in uses the callback its OAuth app registers |
| `JAC_TRANSPORT_CLIENT_HEADER` | The one header a gateway in front of the app writes each request's client address into | A request's client is the address its connection came from. Behind a gateway that is the gateway's for everyone, and the sign-in limits then count every caller together |

### Features

| Variable | Needed for | If empty or missing |
| --- | --- | --- |
| `OPENAI_API_KEY` | The [assistant](../api/assistant.md), and the reviews [AI responsibilities](../concepts/ai-responsibilities.md) ask for (an AI agent's review uses its workspace's own key) | The app runs; the assistant answers "not available right now" and the server log says why. |
| `JAC_LLM_MODEL` | Another model than the one `jac.toml` names, for the assistant and those reviews | `gpt-4o-mini` |
| `JAC_LLM_ADDRESS` | An OpenAI-compatible server other than OpenAI's | `https://api.openai.com/v1` |
| `LLM_MODEL` | The model name a review reports when its responsibility names none. It does not choose the model that answers; `JAC_LLM_MODEL` does | `gpt-4o-mini` |
| `SSO_GOOGLE_CLIENT_ID`, `SSO_GOOGLE_CLIENT_SECRET` | [Google sign-in](sso.md), together with `JAC_AUTH_ORIGIN` | The sign-in page shows no Google button. |
| `SSO_GITHUB_CLIENT_ID`, `SSO_GITHUB_CLIENT_SECRET` | [GitHub sign-in](sso.md) (an OAuth app, not the GitHub App) | The sign-in page shows no GitHub button. |
| `GITHUB_APP_ID`, `GITHUB_APP_SLUG`, `GITHUB_APP_CLIENT_ID`, `GITHUB_APP_CLIENT_SECRET`, `GITHUB_APP_PRIVATE_KEY` | The [GitHub integration](github-app.md) | The GitHub page says GitHub is not set up on this server instead of failing; `GithubStatus` names the missing ones. |
| `GITHUB_APP_WEBHOOK_SECRET` | Verifying signed webhook deliveries | Every delivery is answered `401`. |
| `FLOWLINE_SECRETS_KEY` | Sealing each workspace's own model key before it is stored. Any long random string, never changed afterwards | The Models and keys page cannot save a key. |
| `GRAFANA_ADMIN_PASSWORD` | `/metrics`: the password of its basic auth (user `admin`) | `/metrics` answers `404`. |

### Postgres

Read by a program built for the place in `deploy/postgres`
([Run on Postgres](run-locally.md#run-on-postgres)).

| Variable | Sets | If missing |
| --- | --- | --- |
| `DATABASE_URL` | The database's address, `postgresql://user:password@host:port/database` | The program cannot open its store |
| `JAC_STORE_TLS` | `off` uses no TLS, for a database on your own machine | `verify`: the server's certificate and host name are checked |

### Knobs the gates use

A deployment keeps the defaults. CI shortens them so a gate sees a scheduled
pass within a minute.

| Variable | Default | Meaning |
| --- | --- | --- |
| `FLOWLINE_SYNC_INTERVAL_SECONDS` | `300` | Seconds between passes of the scheduled GitHub sync, never under 10 |
| `FLOWLINE_SYNC_MAX_WORKSPACES` | `20` | Workspaces one pass takes; `0` means every bound workspace |
| `FLOWLINE_AI_INTERVAL_SECONDS` | `30` | Seconds between passes of the AI runner, never under 5 |
| `FLOWLINE_AI_BACKOFF_SECONDS` | `30` | The base wait before a failed review is tried again |
| `FLOWLINE_AI_LEASE_SECONDS` | `360` | How long a claimed run is held before another pass may take it back |
| `FLOWLINE_AGENTS_PAUSED` | unset | `1` stops the AI runner claiming runs |
| `FLOWLINE_FAKE_LLM` | unset | `1` swaps the review's model for a fixed reviewer |
| `GITHUB_API_BASE`, `GITHUB_WEB_BASE` | `https://api.github.com`, `https://github.com` | Pointing the integration at a stand-in (the CI stub) |

??? example "The full `.env.example` template"

    ```bash
    --8<-- ".env.example"
    ```

## `jac.toml`, table by table

`[project]`
:   `name = "flowline"`, its `version`, and `neojac = "{{ jac_version }}"`, the
    release line the project is written for. `exclude` keeps `docs/`,
    `tests/`, `brand/`, `assets/` and `styles/` out of the project's modules.

`[fmt]`
:   `notes = true`: when `neojac fmt --fix` removes a comment or a docstring
    from a source, what it said is kept in the module's notes,
    `notes/<module>.md`. `exclude` leaves `docs/`, `tests/` and `brand/`
    unformatted.

`[test]`
:   Where `neojac test` looks for tests.

`[llm]`, `[llm.openai]`
:   The assistant's model: the `openai` plugin and `model = "gpt-4o-mini"`.
    The key is never written here: it is `OPENAI_API_KEY` where the program
    runs. The assistant's own rules (answer only from the snapshot, never
    invent people or dates) are `ASSISTANT_RULES` in
    `services/assistant/assistant.jac`.

`[dependencies.pypi]`
:   The Python packages the server imports: `requests`, `pyjwt`,
    `cryptography` and `prometheus_client`.

`[npm."eco/web"]`, `.dependencies`, `.devDependencies`
:   The client's npm tree, in `eco/web/`: React, Radix, Tailwind, the fonts
    and Vite. `neojac install` writes that directory's `package.json` and
    `package-lock.json` from these tables, so edit the tables, not the files.
    `eco/web/vite.config.ts` and `eco/web/index.html` are the project's own
    and are tracked.

## `archwire.jac`

The project's architecture is one file at its root.

`graph spaces`
:   Two spaces and one app. `space api: native` holds `models`, every
    `services.*` module and the review engine (`review.*`): the server.
    `space site: browser` holds `pages.*`, `components.*` and `lib.*`, with
    `main` as its entry: the client. `app flowline { run api; serve site; }`
    is the one program that runs the first and serves the second.

`graph import`
:   Every import between the project's own modules, as a wire:
    `provider ++> consumer { names }`. A source file imports only packages and
    the standard library; a name it uses from another module of the project
    reaches it through its wire here.

## The Postgres place

`deploy/postgres/jac.toml` is a *place*: a directory that says which plugin
provides each abstraction where the program runs. It names the `pgstore`
package (a git repository, pinned by `rev`) as the `store`, names neojac's
standard plugins for the rest, and sets the store's `schema` to `flowline`.
The model plugin is the project's own choice (`[llm]` in `jac.toml`), whatever
the place. A build with `--place deploy/postgres` is the same sources with the
graph kept in Postgres; a build without it keeps the graph in SQLite.
