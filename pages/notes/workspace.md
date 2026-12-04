# workspace

flowline - Workspace (/workspace): every setting, one section at a time. A rail
picks the section and `?tab=<section>` names it. /github renders this page too,
since the GitHub App sends its install round trip there, on the GitHub section.

Implementations for the Workspace page.

## WorkspacePage

Projects and Roles render from these too: one workspace read on
mount, whichever sections the reader scrolls to.

Every role's responsibilities, read beside the workspace for the
Roles section's chips; only this page shows them here.

Moves when a read lands, so the GitHub section's own lists can follow.

Read during the first render, so the rail and the deep link are right
from the first paint. Only this section is drawn.

An address that names a section shows it: on the first load, and when a
link elsewhere (the sidebar, the palette) asks for another. Rail clicks
only rewrite the URL, so they never come through here.

## WorkspacePage.loadRoster

One read for the roster, projects, repos, the org's managed roles
(the row menus and the member dialog; none means free text there)
and the steps the Roles section names.

## WorkspacePage.setField

NOTE: `{**form, key: value}` compiles to a JS object literal with a
LITERAL "key" property. Build a copy and subscript it instead.

## WorkspacePage.openEdit

A row saved before names were split shows its display name as the
first name until it is saved again.

## WorkspacePage.saveMember

A role still sitting in the draft box counts; losing typed input on
save is the setup-wizard bug all over again.

## WorkspacePage.applyRoles

SetMemberRoles overwrites only the roles and answers with the saved row,
so one call updates the table without reloading the roster.

A role typed on this member may be new to the workspace.

## WorkspacePage.applyProjects

Only the differences are written: a project the menu never listed (an
archived one someone is still on) is left exactly as it was.

## WorkspacePage.selectSection

Keep the section in the URL so it is linkable and survives a reload, but
replace rather than push: Back should leave the page. Any OAuth callback
params are dropped here too, which stops a refresh replaying a burned
install nonce. An address already on this section keeps its GitHub list.
