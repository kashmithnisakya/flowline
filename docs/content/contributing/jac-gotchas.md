# Jac gotchas

Traps that already cost real debugging time in this codebase on neojac. Most
pass `neojac check` and only show at run time or in the browser. Read
`neojac docs start/primer` before writing `.jac`: the syntax looks like Python
and JSX but is neither.
{ .fl-lede }

## Spaces and wires

`archwire.jac` at the root says which program every module is part of and
which names each module takes from another. There are no placement pins and
no import list to keep in step.

| Space | Host | Modules |
| --- | --- | --- |
| `api` | native (the server program) | `models`, `services.*`, `review.*` |
| `site` | browser (the pages) | `main` (its entry), `pages.*`, `components.*`, `lib.*` |

`app flowline { run api; serve site; }` joins them: one program runs the API
and serves the pages.

- **A source file never imports another module of the project.** Each such
  import is a wire in `archwire.jac`'s `graph import` block, written
  `provider ++> consumer { names }`:

    ```jac
    lib.run ++> components.agents.AgentTable { launch }
    models ++> components.agents.AgentRow { AgentView, StepView }
    ```

    Imports of the standard library, `stdjac` and npm or PyPI packages stay
    in the source.
- **A module is in a space by its path.** A new file under `services/` is
  the server's and one under `pages/`, `components/` or `lib/` is the
  browser's, with no line to add. A new top-level folder is in no space until
  a pattern names it.
- **`constants` is in no space.** Each side that wires it in compiles it for
  itself, which is how the server and the pages share one vocabulary.
- **A walker wired to a page is a request.** `root spawn W(...)` in the
  browser calls the server; the types the walker reports are wired the same
  way, so a page builds and reads the server's own `obj` types.
- **A `glob` does not cross.** A value of a server module cannot be wired to
  a page (`E5090`): put it in `constants`.
- **A module under a space's pattern is checked there though nothing imports
  it.** A file that is no part of the program belongs under `[project]
  exclude` in `jac.toml`, as `brand/` and `docs/` are.

## Sources, annexes and notes

- **A source carries no comment and no docstring.** A comment in a module
  stops the build as a type error does. What it would say goes in `notes/<module>.md` beside the
  module, under a `## Name` heading (`## Name.field` for a member);
  `neojac fmt --fix .` moves a comment there for you (`[fmt] notes = true`).
  These docs read their descriptions from the same notes.
- **Every body is in the module's impl annex**, `impl/<module>.impl.jac`.
  The module holds declarations only, so it reads as an interface.
  `neojac fmt --fix .` moves an inline body out.
- **An `impl` of an ability restates its event**:

    ```jac
    impl ListMembers.gather with Members entry {
        report read_members(here);
    }
    ```

- **Keep every lint rule.** Do not add `human_mode` or `kind = "fixtures"`
  to `jac.toml` to quiet one.
- **Never move an archetype between modules.** Kept data is typed by the
  module that declares it, and a program stops at start on data that no
  longer fits ([Architecture](../concepts/index.md#server)).

## Client state and async

??? danger "State read after a write in the same handler is the value last shown"

    A `has` field read after it is assigned, in the same handler, in a
    function the handler calls or after an `await`, is still the value of the
    last render. Pass what was just chosen as an argument or keep it in a
    local. Use a `Ref` for a value another handler needs in the same tick
    (`pickedRef` on the board and the flow line page). Build a new list in a
    local and assign it once.

??? danger "Calling an `async def` only makes a coroutine"

    Nothing runs until it is awaited, and a browser space has no tasks to
    give one to. `lib/run.jac` is how the client starts work:

    | Helper | Use |
    | --- | --- |
    | `launch(save())` | Run one without waiting for it |
    | `together([a(), b()])` | Run several at once; the awaited result is their results in order, each a `Kept` (read `.value`) |
    | `shared(load())` | One load that several callers await; each reads `.value` |

??? danger "A handler prop called as a statement drops an async handler"

    A handler prop may be a plain function or an `async def`. Called as a
    statement, an async one's coroutine is dropped silently and nothing
    happens. A component calls a handler as `launch(onSave())`, or hands it
    on as a value lambda (`lambda { onPick(id) }`, with no `;`).

??? bug "A coroutine is awaited once"

    A second `await` of the same coroutine fails. Keep one load for several
    callers in `shared(...)` and let each await that.

??? bug "A dict through a promise comes back a JavaScript object"

    A dict that settles through a JavaScript promise is a plain object on the
    other side, not a Jac dict. `Kept` (`lib/run.jac`) holds a result so it
    comes back as it was: `together` and `shared` give `Kept`s for this
    reason.

??? bug "A missing dict key raises in the browser"

    `d["k"]` on a dict without `k` raises. Test with `"k" in d` first.

??? bug "Elements directly inside `{if ...}` slots need `key` props"

    Give each one an explicit `key`.

??? bug "A Radix `Select` shows its placeholder only for `\"\"`"

    A sentinel such as `"none"` with no matching item renders an empty trigger.
    Seed `""` for "nothing picked"; keep a sentinel only where an item carries
    it.

??? bug "A `has` flag cannot arbitrate a shared Escape"

    A Radix dialog flips its own open state during the same keydown that
    reaches a page-level listener. Ask the DOM instead:
    `[role=dialog][data-state=open]`.

??? bug "Open a dialog from a menu item only once the menu has closed"

    The menu's exit animation delays its unmount, and the unmount pulls focus
    out of a dialog opened in `onSelect`. Record the ask in `onSelect` and
    open the dialog once the menu has closed
    (`components/common/FilterSets.jac`).

??? note "Keep the exactly-once defences"

    A route change can remount a page. A one-shot URL parameter is read in
    entry and consumed in the effect that acts on it, and a call that must
    reach the server exactly once (the GitHub install completion) strips the
    parameter and starts the call **before** the first `await`, keeps the
    in-flight promise in module state, and awaits that same promise from
    every mount. A flag or a `Ref` is per instance, so keep those patterns.

## Styles

??? bug "Tailwind scans only the sources `styles/global.css` names"

    The bundler's root is `eco/web`, so Tailwind finds no Jac source by
    itself. The `@source` lines at the top of `styles/global.css` name
    `components`, `pages`, `lib` and `main.jac`. A new top-level folder of
    pages or components needs a line there, or its classes are dropped from
    the bundle and the page renders unstyled.

## Server

??? danger "A scheduled function runs on the thread that accepts requests"

    A `@schedule` tick (the GitHub sync, the AI runner) blocks every request
    while it runs. A tick only claims work or writes, and hands anything that
    waits (GitHub, a model) to a thread of its own.

??? bug "The store has no query language"

    A graph reference loads what it names and its filter runs in the program.
    Keep the working set small with the readers in `models.jac`, read totals
    from the tallies, and page in the program
    ([Architecture](../concepts/index.md#lists-page-and-rows-go-out-once)).

??? bug "A walker's fields come back in the response"

    An accumulator field ships every row a second time. Build rows in a local
    and report once.

??? danger "Write `status` through `Task.set_status`, never by assignment"

    `set_status(status, stamp)` stamps `done_at` when a task enters Done and
    clears it when it leaves (a constructor passes `done_at` itself). The
    Overview's weekly Done count, `TaskHistory` and the snapshot's
    done-in-period read `done_day(t)` and `moved_to_done(t)` from
    `services/util.jac`, so a bare `t.status = ...` makes them disagree.

??? danger "`UpdateTask` overwrites every field it is sent"

    Every page that opens the task sheet (`components/board/TaskDialog.jac`)
    must carry `start_date` in its form and pass it on save, or a save
    clears it. The checklist is deliberately
    **not** part of the form: only `AddChecklistItem`, `SetChecklistItem` and
    `RemoveChecklistItem` write it, each applied at once, and a page that opens
    the sheet passes `taskId`, `checklist` and an `onChecklist` that swaps the
    reported view into its rows.

??? note "Never name a module after an npm package it imports"

    The toaster lives in `components/ui/toaster.jac`, not `sonner.jac`,
    because a module named for the package it imported once resolved to
    itself.

## Defences written for the earlier runtime

The client code still guards against these traps, which were met on the Jac
runtime the app ran on before neojac. None has been checked again on neojac,
so leave the guards in place and test before relying on either behaviour.

- A computed key in a dict-literal spread (`{**form, key: v}`): the code
  copies first and assigns after (`updated = {**form}; updated[key] = v;`).
- `xs and xs[0].field` as a guard on an empty list: the code tests
  `len(xs) > 0`.
- `max()` and `min()` over a list, and `len()` on a dict: the client computes
  peaks in a loop and tracks emptiness in a `bool`.
- A name first assigned inside an `if` and read after it: the code
  initialises it before the branch.
- A local in a nested `def` or an `impl` that reuses the name of a prop, a
  `has` field or a render local: the code picks names nothing enclosing uses.
- A method or an imported function named `set<Field>` beside a `has <field>`:
  the code never names one so.
- `is None` on a value that may be JavaScript's `undefined`.
- A function reachable from an effect's body that returns `None`: an early
  exit returns a no-op cleanup instead.
