# Verification and CI

There is no unit test suite. Changes are verified by the compiler's check and
by smoke gates that drive the built program over HTTP and in a real browser,
once on the standard store and once on Postgres.
{ .fl-lede }

## Before you push

```bash
neojac fmt --fix .                                    # format and apply the fixes
neojac check flowline                                 # the server space and the site
neojac build flowline                                 # the program and the pages
JAC_FLOWLINE_DATA=$PWD/.gate-data dist/flowline-*/flowline &
python3 tests/smoke/api_gate.py http://127.0.0.1:8000
```

- `neojac check flowline` checks the whole app at once: both spaces, every
  module and every wire in `archwire.jac`.
- Format with the release CI installs (`NEOJAC_VERSION` in
  `.github/workflows/ci.yml`). The formatter's output is the release's, so
  another release's formatting fails `neojac fmt --check .`.
- A build does not restart a running program, and a program left running
  keeps its port. Stop the old process before you start the new one.
- `JAC_FLOWLINE_DATA` gives the gates a data directory of their own, so they
  do not write into `.jac/data/flowline`.
- After touching walkers or `owned()`, run a two-account isolation gate (see
  [Tenancy and security](../concepts/security.md#verifying-isolation)).

## What CI runs

`.github/workflows/ci.yml` runs on every pull request and on pushes to `main`
and `dev`. It installs the neojac release `NEOJAC_VERSION` names.

=== "check: neojac check / fmt"

    1. Installs the pinned neojac and runs `neojac install`, since the check
       resolves imports in the PyPI packages `jac.toml` lists.
    2. `neojac check flowline`.
    3. `neojac fmt --check .`, which still runs when the check fails, so one
       run reports both.

=== "serve: app builds / API gates / browser"

    The job runs twice, as a matrix: `sqlite` (the standard store, a SQLite
    file) and `postgres` (the place in `deploy/postgres`, beside a
    `postgres:17` service container).

    1. Installs the pinned neojac and runs `neojac install`.
    2. **Build.** `neojac build flowline` for `sqlite`. For `postgres`:
       `neojac install` in `deploy/postgres`, a copy of its `eco/jac` into
       the project's `eco/`, `neojac build flowline --place deploy/postgres`,
       and `DATABASE_URL` and `JAC_STORE_TLS=off` in the job's environment
       ([Run on Postgres](../get-started/run-locally.md#run-on-postgres)).
    3. Starts `tests/smoke/github_stub.py`, a local stand-in for the GitHub
       endpoints the app calls, and exports App variables pointing at it
       (`GITHUB_API_BASE`, `GITHUB_WEB_BASE`, a generated private key), with
       the [knobs the gates use](../get-started/configuration.md#knobs-the-gates-use).
    4. Starts the built program with `tests/smoke/serve.sh`, on
       `127.0.0.1:8000`, with its data in `.gate-data` and
       `JAC_TRANSPORT_CLIENT_HEADER=x-gate-client`, so each gate account
       counts as a client of its own against the registration limit.
    5. **API gate** (`tests/smoke/api_gate.py`): anonymous calls are `401`,
       register and sign-in work, the core walkers answer, paging and the
       tallies agree with the rows, a second account reaches none of the
       first's saved filter sets, and a burst of concurrent reads succeeds.
    6. **Webhook gate** (`tests/smoke/webhook_gate.py`): the connect round
       trip binds the installation, the poll back-fills, signed deliveries are
       queued by the receiver and applied by the drain, workspaces stay
       isolated, and a scheduled pass runs.
    7. **Automation gate** (`tests/smoke/automation_gate.py`): the Software
       team template's steps, entry rules and triggers, a step's rule turning
       a manual move away, and GitHub labels, a linked PR, a review and a
       merge moving one issue down the line.
    8. **Agents gate** (`tests/smoke/agents_gate.py`): a move onto a role's
       step queues the role's responsibilities, each skip writes its log
       line, the scheduled runner reviews a queued run (with
       `FLOWLINE_FAKE_LLM=1`), retries and failures land as they should, and
       a run is taken back after the server is killed mid review and started
       again.
    9. **Browser gate** (`tests/smoke/browser_gate.py`, Playwright): sign up,
       finish the three-step setup on the Simple template, land on the board
       with the new-task dialog open, create a task from the board and see
       it survive a reload, check the pages read the account once, turn on
       AI and give a role code review, check a proposal from Ask is drawn
       dashed until it is applied, then land on GitHub's install redirect
       against the stub and check the page completes it with exactly one
       callback. A failure uploads a screenshot.
    10. Prints the tail of the server's and the stub's logs, pass or fail.

=== "docs: build"

    `.github/workflows/docs.yml` builds this site with `--strict` on pull
    requests that touch `docs/`, the Jac sources the reference reads, or
    `jac.toml`, and deploys it to GitHub Pages from `dev`. See
    [Writing these docs](docs.md).

## Run the gates yourself

The gates take the server's address and, all but the API gate, the stub's:

```bash
python3 tests/smoke/github_stub.py 8099 &             # the GitHub stand-in
# export the App variables and the gate knobs the CI job sets, then:
bash tests/smoke/serve.sh                             # the built program, in the background
python3 tests/smoke/api_gate.py        http://127.0.0.1:8000
python3 tests/smoke/webhook_gate.py    http://127.0.0.1:8000 http://127.0.0.1:8099
python3 tests/smoke/automation_gate.py http://127.0.0.1:8000 http://127.0.0.1:8099
python3 tests/smoke/agents_gate.py     http://127.0.0.1:8000 http://127.0.0.1:8099
```

The browser gate needs Playwright and its Chromium once:

```bash
pip install playwright
playwright install chromium
python3 tests/smoke/browser_gate.py http://127.0.0.1:8000 http://127.0.0.1:8099
```

- `serve.sh` starts the first `dist/flowline-*/` it finds, writes
  `serve.log` and `serve.pid`, and takes another port from
  `FLOWLINE_GATE_PORT` and another data directory from `FLOWLINE_GATE_DATA`.
- The agents gate stops the server and starts it again with the command in
  `FLOWLINE_GATE_RESTART` (`bash tests/smoke/serve.sh` in CI).
- The gates register accounts of their own on every run. `serve.sh` keeps
  what they write in `.gate-data`, apart from your working data.

## Browser QA by hand

Use `neojac browse` (or Playwright) against a served build.

```bash
neojac browse open http://127.0.0.1:8000/
neojac browse snapshot -i          # what can be acted on, with its refs
neojac browse click @e3
neojac browse errors --clear       # what the page raised, then forget it
```

- Assert on rendered text, not only coordinates. A stale `@eN` ref can produce
  a phantom pass.
- HTML5 drag and drop does not fire from synthetic drags; dispatch a
  `DragEvent` with a `DataTransfer` from `eval` to test the board.
- A route change can remount a page. A test that counts requests (like the
  install completion) must expect the deduplicated count.
