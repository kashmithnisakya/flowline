# Working in this Jac project

This is a [Jac](https://www.jaseci.org/) project built with
[neojac](https://github.com/jaseci-labs/neojac). Jac's syntax is easily
confused with Python or JSX, and neojac is a clean break from jaclang (the
`jac` CLI): code and commands from jaclang's documentation do not apply.
Before writing or editing `.jac` files, consult the manual that ships with
the compiler.

## The manual

- `neojac docs` -- list every page; `neojac docs <page>` prints one
  (`neojac docs start/primer` is the language in one page)
- `neojac docs <word>` -- what defines a keyword, an operator, a diagnostic
  code (`E1307`), a module or a `jac.toml` key
- `neojac docs search <text>` -- the pages that mention a text
- `neojac skills` -- playbooks for common tasks; start with
  `neojac skills writing-jac` and, for the pages, `pages-and-components`

## The rules a neojac project keeps

- A source file holds declarations only: every body is in
  `impl/<module>.impl.jac` beside it, and every explanation in
  `notes/<module>.md` (`## <name>` per declaration). No comments and no
  docstrings in `.jac` files.
- Imports between this project's own modules are wires in `archwire.jac`
  (`provider ++> consumer { names }`), never `import` statements.
- Never set `human_mode = true` or `kind = "fixtures"` in `jac.toml`.

## Validate your work

- `neojac check flowline` -- check the whole app (the server space and the
  site). A diagnostic's code is looked up with `neojac docs <code>`.
- `neojac fmt --fix .` -- format and apply the fixes; CI runs
  `neojac fmt --check .`.
- `neojac build flowline` -- build the program and bundle the pages into
  `dist/`; this is what reports a page that fails to bundle.
- `dist/flowline-*/flowline` -- serve it (`JAC_FLOWLINE_LISTEN` is the
  address, default `127.0.0.1:8000`).
- `tests/smoke/` -- the gates CI runs against the served program; see
  "Verification" in `CLAUDE.md`.
- `neojac browse <action>` -- QA a running app in a browser:
  `neojac browse open http://127.0.0.1:8000`, then `snapshot` (accessibility
  tree with `@e1`-style refs), `click @e5`, `fill @e3 user@example.com`,
  `errors --clear`, `screenshot`, `close`.

## Don't work around neojac bugs: report them upstream

A core goal of Flowline is to exercise and improve Jac itself. Working
around a compiler or runtime bug hides the defect and defeats that goal.

When a reasonable Jac idiom (especially an Object-Spatial Programming
construct) fails, errors, or behaves unexpectedly:

1. First verify it is actually a neojac defect, not a misuse (check
   `neojac docs`, and `neojac skills resolving-diagnostics`).
2. If it is the language or runtime, isolate a minimal repro: the smallest
   project that shows it, the command, what was expected and what happened.
3. Report the defect with that repro and say what it blocks. Ask before
   opening an issue or a pull request on `jaseci-labs/neojac` or on a plugin's
   repository.
4. Do **not** rewrite app code to avoid the construct, and do not restore
   jaclang's meaning with a shim: where neojac means something else, port to
   what it means. If the affected work cannot go on, explain the concrete
   blocker and continue any independent work that remains possible.
