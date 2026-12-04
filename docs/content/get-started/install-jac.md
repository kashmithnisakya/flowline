# Install neojac

flowline is written entirely in [Jac](https://www.jaseci.org/): the graph
model, the walker API and the React client. It is built with **neojac**, the
Jac compiler and toolchain. neojac ships as a single native binary with its own
CPython and Node, so there is no Python, pip or Node to set up first.
{ .fl-lede }

## Install the release CI uses

`jac.toml` says which release line the project is written for:

```toml title="jac.toml"
[project]
neojac = "{{ jac_version }}"
```

CI installs one exact release of that line, named by `NEOJAC_VERSION` in
`.github/workflows/ci.yml`. Install the same one:

```bash
curl -fsSL https://github.com/jaseci-labs/neojac/releases/latest/download/install.sh \
  | bash -s -- --version 0.5.9
```

The binary lands in `~/.local/bin/neojac`. Make sure that directory is on your
`PATH`, then confirm:

```console
$ neojac --version
```

!!! warning "Format with the release CI installs"

    The formatter's output is the release's. CI runs `neojac fmt --check .`
    with the release in `.github/workflows/ci.yml`, so a newer `neojac` on
    your `PATH` can produce formatting that CI rejects. If you keep several
    binaries around, check which one runs with `which -a neojac`.

To install the newest release instead (for trying things out, not for this
repo), drop `--version`:

```bash
curl -fsSL https://github.com/jaseci-labs/neojac/releases/latest/download/install.sh | bash
```

## The documentation ships with the compiler

Jac's syntax looks like Python and JSX but is neither. The `neojac` binary
carries the documentation for its own release, so read it before writing
`.jac`:

```bash
neojac docs                    # the map: every section and its pages
neojac docs start/primer       # the language in one page
neojac docs search walker      # find pages by text
neojac docs E1308              # what a diagnostic code means
neojac skills                  # playbooks for common tasks
```

A page is named by its path (`apps/server`) or the last part of it, and a
keyword, a builtin, a `jac.toml` key or an environment variable is answered
with what defines it.

## The commands you will use

Run them from the project's root, the directory with `archwire.jac`.

| Command | What it does |
| --- | --- |
| `neojac install` | Installs the PyPI and npm packages `jac.toml` lists and records them in `jac.lock` |
| `neojac check flowline` | Checks the app's programs for errors without building: syntax, names, types and the project's rules |
| `neojac fmt --fix .` | Formats every `.jac` file and rewrites what has a fix |
| `neojac fmt --check .` | Changes nothing and lists the files that would change, the form CI enforces |
| `neojac build flowline` | Builds the app into `dist/flowline-<platform>/`: the program `flowline` and the pages beside it |
| `neojac run flowline` | Builds the app as `build` does, then runs it |
| `neojac dev flowline` | Builds it, starts it, and builds again what each edit reaches |
| `neojac browse <action>` | Drives a browser against a running app: `open`, `snapshot`, `click`, `fill`, `errors` |

flowline is one app, `flowline`, declared in `archwire.jac`: it runs the
server's space (`api`) and serves the client's (`site`).

## Moving to another release

1. Change `NEOJAC_VERSION` in `.github/workflows/ci.yml` (and `neojac` in
   `jac.toml` when the release line changes).
2. Install that release with the command above.
3. Run `neojac fmt --fix .` and commit the formatting diff with the change.
4. Run `neojac check flowline`, then build, start the built program and run
   the smoke gates ([Verification and CI](../contributing/verification.md)).

!!! danger "Kept data is typed by the program that wrote it"

    A node type that is renamed, moved to another module or given a field
    without a default no longer fits the data a store already holds, and the
    server then stops at start and says what does not fit. Give a new field a
    default, and never move an archetype. `neojac docs apps/data` has the
    rules.
