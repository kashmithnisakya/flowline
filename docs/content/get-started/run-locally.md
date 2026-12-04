# Run locally

Two ways to run the app, what it listens on, where the data
goes, and how to run it on Postgres instead of the local store.
{ .fl-lede }

## Install dependencies

```bash
neojac install
```

`neojac install` reads `[dependencies.pypi]` (Python packages such as
`requests`, `pyjwt` and `cryptography`) and the npm tree `[npm."eco/web"]`
(React, Radix, Tailwind and friends) from `jac.toml`, and records exactly what
it installed in `jac.lock`. The Python packages go into `.jac/venv`; the npm
tree is installed in `eco/web/`, where neojac writes `package.json` and
`package-lock.json` from `jac.toml` (both are gitignored). Run it again
whenever those tables change.

## Load the environment

Nothing has to be set for a first run. Each optional feature reads its
variables from the **process** environment; the `.env` file is not read by the
server, so export it into the shell before starting:

```bash
cp .env.example .env        # once, then fill in what you need
set -a; . ./.env; set +a
```

[Configuration](configuration.md) lists every variable. With none set, the app
runs, the assistant answers "not available right now", the sign-in page offers
email and password only, and the GitHub page says GitHub is not set up on this
server.

## Choose a mode

=== "Build and run"

    ```bash
    neojac run flowline
    ```

    Builds the app as `neojac build flowline` does, then runs it. One program
    serves the client's pages and the API on one address,
    `http://127.0.0.1:8000`. This is the form the smoke gates drive and the
    form a deployment runs.

    The build leaves the app in `dist/flowline-<platform>/` (for example
    `dist/flowline-linux-x86_64/`): the program `flowline`, the client under
    `pages/`, and the Python packages under `lib/`. Once built, the program
    starts on its own:

    ```bash
    neojac build flowline
    dist/flowline-linux-x86_64/flowline
    ```

=== "Rebuild as you edit"

    ```bash
    neojac dev flowline
    ```

    Builds the app, starts it, and from then on builds again what each edit
    reaches. The page is served by Vite's dev server at
    `http://127.0.0.1:8000` (`--listen` takes another address or port), and the
    server program listens on a free port of its own: the dev server passes on
    to it every request that is not its own. A page edit is one compile and the
    open page reloads; the program is stopped and started again only when what
    it is made from changed. A build that fails prints the diagnostics and
    leaves what is running as it was.

Stop either with ++ctrl+c++.

## The address

The app listens on `127.0.0.1:8000` unless `JAC_FLOWLINE_LISTEN` says otherwise:

```bash
JAC_FLOWLINE_LISTEN=0.0.0.0:8080 neojac run flowline
```

An address it cannot listen on is said in one line and the program stops
before it opens its data:

```text
flowline can't listen on 127.0.0.1:8000: Address already in use. To listen elsewhere, start it with JAC_FLOWLINE_LISTEN=<host>:<port>.
```

It never moves to another port by itself.

## First run

1. Open <http://127.0.0.1:8000> and choose **Sign up** (or go straight to
   `/login?mode=signup`).
2. **Name your workspace** and its first project. One account is one
   organization: everything it owns hangs under the account's own graph root,
   and every task belongs to a project.
3. **Add people** to the roster, or skip. They are assignees, not accounts:
   nobody gets an email or a login.
4. **Pick how work moves**: Simple (To do, Doing, Review, Done; recommended),
   Software team (seven steps and four roles), or Draw my own. A template
   opens the board with a new task ready to type (`/board?new=1`); Draw my own
   goes to the flow line page to draw the steps yourself. The board's step
   groups are the steps you end up with. See
   [Flow lines](../concepts/flow-lines.md).

Setup resumes at the first unfinished step, and once a flow line exists
`/setup` sends you to the board.

## Useful local URLs

| URL | What is there |
| --- | --- |
| `/` | The public landing page |
| `/login` | Sign in; `?mode=signup` opens the sign-up tab |
| `/flowlines`, `/board`, `/roadmap`, `/overview`, `/ai`, `/workspace` | The app (signed in) |
| `/setup` | The setup wizard |
| `/workspace?tab=github` | The GitHub connection (`/github`, the App's callback, renders the same section) |
| `/workspace?tab=preferences` | The theme |
| `/__jac/auth/` | What signing in takes, as JSON. It answers `200` as soon as the server is up, so the gates wait on it. |
| `/metrics` | Prometheus metrics, with basic auth, when `GRAFANA_ADMIN_PASSWORD` is set; `404` otherwise |

## Where the data lives

By default the app keeps its data in `.jac/data/flowline` in the project:

| File | Holds |
| --- | --- |
| `graph.db` | The graph: every workspace's nodes and edges, in SQLite |
| `accounts.db` | Accounts and sessions |

`JAC_FLOWLINE_DATA` names another directory. The default is an absolute path
fixed when the app is built, so a program copied to another machine needs the
variable set.

!!! tip "A clean store for an experiment"

    `neojac run flowline --fresh` starts with no data. What the app kept is
    not deleted: the directory is moved to one beside it named for the moment.

## Run on Postgres

The graph can be kept in Postgres instead of the SQLite file. Nothing in the
sources changes: the app is built for the *place* in `deploy/postgres`, whose
`jac.toml` names the Postgres store plugin.

```bash
(cd deploy/postgres && neojac install)   # fetches the plugin into deploy/postgres/eco
mkdir -p eco && cp -R deploy/postgres/eco/jac eco/jac
neojac build flowline --place deploy/postgres

export DATABASE_URL=postgresql://flowline:<password>@127.0.0.1:5432/flowline
export JAC_STORE_TLS=off                 # only for a server that speaks no TLS
dist/flowline-linux-x86_64/flowline
```

- The plugin's install puts the package under `deploy/postgres/eco`, and a
  build of the project for the place looks under the project's own `eco`, so
  it is copied there. `eco/jac/` is gitignored.
- The first start makes the schema `flowline` and its tables, so the database
  user needs the right to create a schema.
- The plugin checks the server's certificate unless `JAC_STORE_TLS=off`, which
  is for a database on your own machine.
- Accounts are still kept in `accounts.db` in the data directory: the place
  keeps the standard accounts plugin.

!!! note "Build the place on Linux"

    The plugin release the place pins (`pgstore` v0.2.1) builds on Linux,
    which is what CI runs. On macOS its build fails on a socket option macOS
    does not have.

## Troubleshooting

| Symptom | Cause and fix |
| --- | --- |
| `flowline can't listen on ...: Address already in use` | Another program (often an earlier run) holds the port. Stop it, or set `JAC_FLOWLINE_LISTEN`. |
| `flowline can't start with the data it kept in ...` | A node type changed under kept data. Give the new field a default, or start with `--fresh`. |
| Data seems to vanish after building on another machine | The default data directory is an absolute path from the build. Set `JAC_FLOWLINE_DATA`. |
| `neojac check flowline` passes but the build fails in Vite | The bundler resolves what the checker does not, such as an npm import. Read the build's output. |
| A page renders with no styling | Tailwind only scans the directories `styles/global.css` names with `@source`. Add the new directory there. |
| A walker answers `500` and the reply says only `<name> failed` | The exception and the calls it passed through are printed on the server's output. |
| GitHub's deliveries are all answered `401` | `GITHUB_APP_WEBHOOK_SECRET` is empty or differs from the App's secret. See [Connect GitHub](github-app.md). |
| The assistant says it is not available | `OPENAI_API_KEY` is not set, or the model account is out of credit. The server log names the cause. |
