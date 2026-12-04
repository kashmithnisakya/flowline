# Contributing

How the repo is laid out, how changes land, and the checklist for the most
common change: a new walker.
{ .fl-lede }

## Repository layout

```text
flowline/
├── archwire.jac             # the two spaces, the app, and every wire between modules
├── jac.toml                 # project, neojac release, model plugin, PyPI and npm packages
├── main.jac                 # the site's entry: the app shell and the stylesheet
├── models.jac               # every node, edge and obj, plus graph helpers
├── constants.jac            # vocabularies shared by the pages and the server
├── impl/  notes/            # the bodies and the notes of the three modules above
├── services/                # the walker API, one folder per section
│   ├── projects/  roster/  tasks/  board/  log/
│   ├── flowlines/  roadmap/  filters/  workspace/
│   ├── insights/  assistant/  agents/
│   ├── github/              # github.jac, events.jac (webhook), schedule.jac, util.jac
│   ├── sharedindex.jac      # data shared across workspaces, under root.shared
│   └── util.jac             # server-only helpers (dates, paging, tags)
├── review/                  # the pull request review engine
├── pages/                   # one module per page; the file's name is its route
│   ├── layout.jac           # path-aware app chrome; guards the signed-in pages
│   └── impl/                # page bodies
├── components/              # presentational components by area
│   └── ui/                  # the primitives: button, dialog, select, ...
├── lib/                     # auth, session, project, workspace, run, dates, ...
├── styles/global.css        # Tailwind sources, brand and step colour tokens
├── eco/web/                 # the page's shell and bundler config
├── deploy/postgres/         # the place that builds the program for Postgres
├── brand/                   # logo.jac and social.jac, the generators of assets/brand/
├── tests/smoke/             # the gates: API, webhook, automation, agents, browser
└── docs/                    # this site
```

Every folder of modules has an `impl/` and a `notes/` beside them:
`services/tasks/tasks.jac` declares, `services/tasks/impl/tasks.impl.jac`
holds the bodies, and `services/tasks/notes/tasks.md` says what each
declaration is for.

## Workflow

- **`dev` is the default branch** and the base for pull requests. `main` is
  protected: branch, open a PR, merge. Direct pushes are rejected for everyone,
  including admins, and merged branches are deleted automatically.
- **Format and check with the neojac release CI installs**
  (`NEOJAC_VERSION` in `.github/workflows/ci.yml`), not whatever `neojac` is
  on your `PATH`; the formatter's output is the release's.
- **Commit messages** carry no `Co-Authored-By` trailers for AI tools.
- **Product copy describes what the app does.** The original design mock
  carried invented testimonials, metrics, pricing and integrations; none of it
  shipped, and the FAQ gives the honest "not yet" answers.
- `PLAN.md` (the working plan) is gitignored; shipped plans are archived in
  `plan-archive/`.

## Style

- No em dashes in notes, docs or copy. Use commas, periods or parentheses.
- A `.jac` source carries no comment and no docstring. Say the one
  non-obvious thing in the module's notes, under the declaration's heading
  (`## Name`, or `## Name.field`); anything longer belongs in `CLAUDE.md` or
  a plan.
- A module holds declarations only. Bodies are in its impl annex.
  `neojac fmt --fix .` moves a stray body or comment where it belongs.
- `.jac` file names are one lowercase word (`flowlines.jac`), and the route
  slug follows.

## Adding a walker

1. **Declare it in the right module** under `services/<section>/`, tagged
   `walker:prot` so the server answers it for a signed-in caller, with its
   fields and each ability without a body. A walker that reports nodes or
   `obj` views declares a `reports` field of their type, and its reports then
   come back in `data.fields.reports`
   ([The response envelope](../api/index.md#the-response-envelope)):

    ```jac
    walker:prot ListProjects {
        has reports: list[list[Project]] = [];
        can start with Root entry;
        can gather with Projects entry;
    }
    ```

2. **Write the bodies in the impl annex**, `services/<section>/impl/<module>.impl.jac`.
   An ability's `impl` restates its event:

    ```jac
    impl ListProjects.start with Root entry {
        visit [here --> [?:Projects]] else {
            report [];
        }
    }

    impl ListProjects.gather with Projects entry {
        report read_projects(here);
    }
    ```

3. **Follow the patterns** ([Architecture](../concepts/index.md#walker-patterns)).
   A box-scoped walker visits its box. A jid-addressed mutation extends the
   section's lookup base (`find_task` and friends) or calls `resolve` plus
   `owned` itself. A list that grows with history pages.
4. **Wire what it uses.** A name from another module of the project (a node
   from `models`, a helper from `services.util`) reaches the walker's module
   through a wire in `archwire.jac`, and the page that spawns the walker
   takes it through one too
   ([Spaces and wires](jac-gotchas.md#spaces-and-wires)). A new module under
   `services/` is the server's with no line to add.
5. **Describe it.** Add a `## <Name>` section to the module's notes, and
   `## <Name>.<field>` for each field: the API reference reads them.
6. **Document it.** Add a `::: walker <Name>` directive to the matching page
   under `docs/content/api/` with a line on what it reports. The docs build
   fails until you do ([Writing these docs](docs.md)).
7. **Verify.** `neojac check flowline`, build and serve
   ([Verification](verification.md#before-you-push)), and call the walker at
   `POST /__jac/spawn/api/services.<section>.<module>/<Name>`
   ([API reference](../api/index.md)).
8. **If it takes an id, gate it.** Add a foreign-account case to the API gate:
   calling it with another account's id must be a no-op.

## Adding a UI primitive

The primitives in `components/ui/` are modules of the project like any
other: a declaration in `components/ui/<name>.jac`, its body in
`components/ui/impl/`, and wires to the components that use it. Nothing
generates or rewrites them, so edit one in place.

- A primitive that wraps an npm package needs the package under
  `[npm."eco/web".dependencies]` in `jac.toml`, then `neojac install`.
- Never name the module after the npm package it imports (the toaster lives
  in `toaster.jac`, not `sonner.jac`).

## Brand assets

The logo variants and the link preview card in `assets/brand/` are committed
files. This docs site publishes the SVGs from there.

`brand/logo.jac` and `brand/social.jac` are the scripts that drew them. They
were written for the Jac runtime the app used before neojac, are left out of
the neojac project (`[project] exclude` in `jac.toml`), and have not been run
with neojac. To change the mark today, change the committed files, and keep
the generators' palette and geometry in step if you edit them.
