# project

The project the board, the flow line and the roadmap are scoped to. It
lives in this browser (PROJECT_KEY) so every page opens on the same one;
the sidebar and the pages' own pickers change it through pickProject, which
tells every mounted listener with a `flowline:project` window event.

## currentProject

The picked project's jid, "" before anything was picked.

## pickProject

Scope every page to `projectId` and tell the mounted ones.
