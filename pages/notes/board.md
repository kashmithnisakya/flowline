# board

flowline - Board page (/board): one project's work as the flow line's
steps, stacked. The groups ARE the flow line steps in designed order, so the
board and the Flow line page cannot disagree; with no flow line yet it falls
back to the six statuses. Stateful shell: data and handlers here; header,
strip, toolbar, groups and sheet are presentational.

The one client import of constants.jac. Beyond sharing the status/kind
mapping, it is what makes the compiler emit constants.js at all: the client
compiles lazily, and a module nothing imports produces no output.

Implementations for the Board page.

------------------------------------------------------------------ columns
The board's columns are the org's flow line steps. Until an org designs one,
the classic six statuses stand in, so a brand-new workspace still has a
board. Every helper works in both modes.

------------------------------------------------------------------- lanes

## BLANK_TASK

Step kinds whose moves open the optional handoff dialog: work that
has been passed to someone else, or has stopped.

The task form's fields, compared against the opened copy to tell
whether the sheet holds unsaved edits.

What the page was asked to open while the sheet held unsaved edits:
kind "task" (id, title) or "new" (lane key); kind "" is nothing.

## SYNC_ROUNDS

The GitHub poll runs on the server's schedule, never on a board open; the
Sync button drives this many increments by hand.

The task poll, and the age past which a tab return refetches: a
snapshot younger than one poll is what the poll would return.

How often an open board applies queued webhook deliveries while they
are live (one keyed store read per tick, no GitHub call); a quiet
connection drains once per task poll instead.

A filter change reaches the account once the picking pauses this long.

## BoardPage

The working set: open tasks plus Done touched in the last week,
which is everything the board renders until "completed earlier"
is opened. Older Done history pages in on demand below.

How many older Done rows exist under the current filters (-1
until the first filtered fetch says), how many pages are in, and
whether the server holds more.

A `has` read after an await is the render-time value, so the
in-flight latch and the newest filters live on refs instead.

A `has` read after a write in the same handler is still the value last
shown. The picked project is therefore also on `pickedRef`, written
wherever `fProject` is: the loader and the project filter's guard read
the ref, and a handler passes what it just chose to the functions it
calls instead of leaving them to read state.

The working set is fetched in pages; past the bound the board
says so rather than quietly showing part of the workspace.

Distinct categories over the whole history, from the snapshot.

The org's roles, for the lane order and colours in the task
dialog's flow line picture.

Seeded from the cache like the other project pages, so the title
does not read "No project yet" until the snapshot lands.

The flow line's name, over the strip.

A delivery reached the server inside its live window (the snapshot
says; a drain that lands rows says so too), so the queue is
polled every DRAIN_MS instead of once per task poll.

Bumped after each drain so the effect below re-arms its timer with
the current state (a setInterval closure would keep the first one).

When the last good snapshot landed (ms), for the focus gate.

The newest snapshot load owns the state: an older one still paging
neither paints its pages nor fetches the rest.

The project on screen, the scope every page shares (lib/project).
"" only until page 1 says which one the server opened on.

The project the loaded rows belong to. While it differs from
fProject a switch is in flight, and the rows on screen stay
rather than blanking until the new set lands.

A tag the card must carry, or "All"; the estimate filter is "All",
"yes" (estimated) or "no" (unestimated). Client-side, like the rest.

The account's saved sets, the one the filters came from ("" none),
its name as this browser last saw it (the first frame's label), and
whether the account's filters have been taken: every change after
that is saved, compared as filterKey + "|" + set on savedRef.

Live search over the loaded board: matches a task title or its
issue/PR number, so one box covers "payment" and "412".

The form and assignees as the sheet opened (or last moved), so
opening another card over edits asks first instead of losing them.

The last fetch failed. With nothing on screen that is a full
panel; with a board already showing, a strip that names the time
of the last good load (loadedAt, "10:42").

A /board?task=<id> deep link (the overview's attention list, the
palette) opens that card once the first load has landed; "new"
opens the create dialog (/board?new=1).

Step groups folded shut (column keys); Done starts folded.

A change Ask has proposed and nobody has answered yet, drawn dashed.

The first frame shows the filters this browser last saw; the
account's own replace them when page 1 lands.

Runs from the render that has the loaded tasks and steps, so openEdit
sees fresh state (reading `tasks` right after `await loadAll()` in boot
would see the pre-load snapshot).

Consume the param only now: on a full load the page mounts
twice (bare, then inside the chrome once login resolves), and
the second mount must still find it. Stripping it here also
keeps a reload or the poll from reopening the card.

Live-ish board: a POLL_MS poll, and a refetch on tab focus only when
the snapshot on screen is older than one poll, both through
refreshTasks -- one walker call, no roster refetch. One manual
useEffect so the listener/interval handles are visible to the cleanup
(entry/exit abilities compile to separate closures).

The assistant dock lives in the layout, not in this tree, so an
applied proposal announces itself with an event rather than leaving
the new card invisible until the next poll.

The command palette, mounted in the layout, asks an already
mounted board to open a card or the new-task dialog.

The sidebar (or another page's picker) scopes the board.

"/" focuses the title filter, N opens a new task (beside a sheet
too) and J/K step the open sheet through the cards, unless the
keys are being typed or a dialog or menu has them. "/" in the
sheet stays there: focus behind it would lose the next Escape.

A change still inside its pause is saved on the way out.

Webhook deliveries queue on the server until the workspace applies
them; while they are live and the board is open that is this timer,
so a merged PR moves its card within a tick rather than on the next
visit. A quiet connection is drained by the task poll instead.

Every filter change after the account's filters were taken reaches
the account, once the picking pauses.

loadAll refreshes everything (boot, and every write that can touch the
roster); refreshTasks is the poll's path and skips the workspace lists,
which are edited on other pages. Both run through loadBoard.

Older Done history: page 1 replaces, later pages append; any filter
change or task write starts over so the rows never go stale.
`pid`/`who`/`cat` are passed, never read from state: a setter's new
value is not visible to the same handler that set it.

keepOpen: the save answers "Save and open", so the sheet moves on to
what was asked for instead of closing.

The new-task dialog's Create: `another` reopens it blank on the same step.

The columns ARE the flow line, so every column question routes through
these rather than a status literal. Page methods, not module defs,
because they all read `steps`.

askDetails=False is a move from the task sheet: no handoff dialog (the
sheet has those fields, a second form would race its Save), no toast.

The saved filters: the filters on screen in their stored form, taking
a stored dict (a set, the account's, this browser's copy), dropping
values that name a row gone from the lists, and saving to the account.

J/K with the sheet open: the next or previous card in board order.

Empty inKey lands the task in the first column. openCreate and openEdit
ask before replacing unsaved edits; showCreate and showTask replace.

Categories are whatever the org has actually typed on its tasks.
Every category the workspace uses, counted server-side: built from the
working set alone it would lose the ones only old Done tasks carry,
and then you could not filter by them.

Tags for the filter dropdown, from the loaded set (unlike categories,
tags are not carried in the snapshot; the working set is enough to
filter what the board shows).

Normalised search query, matched against the title and the issue/PR
numbers, so typing digits finds "#412" and typing words finds a title.

The filters on screen as a saved set stores them, and the board's sets.

One filter predicate for both the working set and the older-Done list,
so a new condition is added once. hideDone and the older-list's own
showAllDone guard stay at the call sites, since they differ per list.

The issue/PR number lives in the synced numeric field OR the tail of
a hand-pasted link, so search the number wherever it actually is.

No flow line AND nothing to show: six empty placeholder columns are noise
on a workspace that has not decided what its columns are yet. A legacy
org that HAS tasks still gets the fallback columns, because hiding the
board would hide its work.
A failed first load also has no steps and no tasks; it must not be
mistaken for a workspace that has not designed its flow line yet.

Everything Done in the working set is recent by construction (the
server's cutoff); older history is its own list, fetched under the
same filters, so the client filter here only guards a filter that
changed while a page was in flight.

The dialog hides its create-issue button once a task carries an issue,
so the number comes from server truth rather than the form dict.

The open card's sub-issue family, resolved from rows already loaded:
its children when it is a parent, its parent's card when it is a child.

One pass over the filtered set per step: its rows, overdue count and
colour, shared by the strip, the groups and the move menus.

The step a proposal would land on, when it belongs to this project.

## BoardPage.boot

One load carries the onboarding gate too: the wizard opens when the
snapshot comes back with no projects.
No GitHub call rides on a board open: the server's schedule polls and
the DRAIN_MS timer applies deliveries while they are live.
A 401 answers an empty snapshot and clears the token: that is a signed
out visitor, not an empty workspace, and the route guard takes it.

## BoardPage.reloadAll

After a write: the working set and the loaded history, together.

## BoardPage.drainDeliveries

A hidden tab and a running sync both skip the tick but keep the
timer going; the sync drains on its own and would race this one.

Rows landed, so deliveries are flowing: back to the short tick.

Quiet: nothing was asked for, and the queue keeps the row for
the next tick.

## BoardPage.pollTick

A quiet connection (no delivery inside the live window) drains its
queue here, ahead of the refresh, so what landed is in the snapshot.

## BoardPage.loadBoard

While a move is in flight its optimistic state is newer than anything
a concurrent fetch started earlier could return, skip.

A first load paints page 1 and lets the rest join behind it; a refetch
keeps the rows on screen until its whole set is in.

Pages of 500; the loop is bounded and says so rather than showing
part of the workspace. Only page 1 carries the workspace lists.

The project this load is for. Page 1 names the one the server
opened on when none was known (or the pick was stale), and the
later pages ask for it by id. When the account's filters, taken
on page 1, name another project, the load starts over on it, once.

The server opened on its default: scope every
page to it.

The next page mounts on this view without a request.

The working set is one sort_order run, so a later page
lands under the cards already in its lanes: nothing moves.

An empty answer must not wipe the category list the filter bar
is built from: an empty page keeps the list it already had.

A filtered fetch owns the count while filters are on; the poll
only refreshes the unfiltered one. The stamp, not the `has`
fields, says which filters are live: on the boot path the
entry ability set them in this same tick. Its project part is
not compared: the snapshot's count is this project's already.

No toast: the page itself says so (full panel with nothing on
screen, a strip with data still showing), and a toast per failed
poll would only nag.

## BoardPage.absorbWorkspace

The workspace lists a page 1 carries, and the lane count the next
first-load skeleton draws.

## BoardPage.filtersOn

The history filters: the project is the scope, and the snapshot's `older`
is that project's count already.

## BoardPage.clearFilters

Back to everything: no filter, no saved set, the Done window shown.

## BoardPage.setProjectFilter

Another project: its working set is fetched (the board holds one
project's), and the cards on screen stay until it lands.

A person who is not on the newly picked project cannot stay the
filter: the assignee menu no longer lists them.

The other project's history count must not stand under this one.

The guard reads `pickedRef`: the pick's own event comes back here before
the page is drawn again, and a guard on `fProject` would not see the
write and would send the event once more.

## BoardPage.adoptFilters

Every filter from a stored dict (a key it lacks is off) and the set they
came from. The title search is left alone: it is never stored.

`pid` is the project the filters are applied under. Gives the person and
the category it set, for a caller that goes on in the same handler.

## BoardPage.takeAccountFilters

The first page with the workspace: the account's filters replace this
browser's copy, and from here on every change is saved. An account that
never saved any keeps what the entry applied, and saves it.

Gives the person and the category now in force, as `adoptFilters` does.

## BoardPage.dropStaleFilters

A filter naming a project that is archived, a person no longer on the
roster (or not on the filtered project) would show
an empty board, or an id in its menu: it is dropped instead.

The filters and the lists to check them against are arguments: the
loader calls this right after it has written both.

## BoardPage.persistFilters

Save the filters on screen to the account, unless they are what it
already holds. This browser keeps a copy for its next first frame.

Quiet: the next change saves the whole set again.

## BoardPage.absorbSet

A saved or renamed set: into the list in name order, and the one the
filters now come from.

## BoardPage.loadOlder

Filters go to the server here (unlike the working set) because the
history is paged: a page filtered on the client would run short and
its total would lie.

What this request is for. A filter change bumps the stamp, and a late
answer to the previous filters is dropped instead of mixed in.

Rows already on screen come from the ref: `olderDone` read after the
await is the value from the render that started this call.

## BoardPage.refreshOlder

A filter change or a task write invalidates the loaded history. With
filters on the count is unknown until a page says so (-1 keeps the
toggle visible without a number); with them off the poll's count stands.

Reload as many pages as were open, so a save does not collapse
history the user had already paged through.

## BoardPage.openById

A card outside the working set (older history, a palette hit): one
owner-checked fetch rather than loading everything to find it.

## BoardPage.setField

NOTE: `{**form, key: value}` compiles to a JS object literal with a
LITERAL "key" property, the variable is ignored and the real field
never updates (inputs appear frozen). Build a copy and subscript it.

## BoardPage.openCreate

A new-task sheet already open keeps its draft and takes the lane asked
for; over an edited task the sheet asks first.

## BoardPage.showCreate

A lane's add row names its own column; otherwise a new task lands in
the first column of the flow line (or the first legacy status), never a
hardcoded "Backlog" that may not exist.

A task always has a project: the filtered one, else the first active.

No due date: a quick capture must not be born due today.

## BoardPage.openEdit

The open card again keeps its edits; another card waits for them.

## BoardPage.openSwitchTarget

The loaded row when there is one (a save may have refreshed it),
else the row the click handed over (older history, a deep link).

## BoardPage.replaceRow

A write from inside the dialog (the checklist) reports the task's fresh
view; swap it into whichever list holds the card so the card updates.

## BoardPage.absorbDetails

The sheet's GetTask hands the open task's notes here: into the form and
its opened copy alike, so loading them never reads as an unsaved edit.

## BoardPage.openTaskById

Jump the open dialog to another card of the same family. A row not in
the loaded working set (deep history) is simply a no-op.

## BoardPage.saveTask

The step's entry rules, checked before sending: a new task has no PR.

Assigning people who are not on the task's project pulls them in.

Gives whether the dialog closed, so "create another" opens the next one
only after a save that went through.

## BoardPage.columnKeys

Left-to-right on the canvas, so the board reads in the order the
org DREW its flow line rather than the order the steps happened to
be created in. Ties (a vertical branch) fall back to sort_order,
which keeps the result stable.

## BoardPage.mappedStatus

The legacy status a column stands for. Written alongside step_id on every
move so insights, GitHub sync and the assistant keep reading `status`.

Without a flow line the key already IS the status; routing it through
kind would collapse "Changes Requested" into "In Progress".

## BoardPage.columnKeyOf

Which column a task is drawn in. A task written before flow lines existed
(or whose step was deleted) has no step_id, so its status decides: it lands
in the first column of the matching kind.

Legacy mode: the column key IS the status, so match it exactly first.
STATUS_KIND collapses "Changes Requested" onto "In Progress"'s kind, so
the fallback below would swallow that whole column.

## BoardPage.moveTo

Optimistic: mutate the card in state and rebind; the server owns the
order. movesRef fences the poll so a stale fetch cannot snap the card
back; on failure the board refetches server truth. An anchorId asks
for the spot beside that card; in the card's own column that is a
pure reorder (no toast, no handoff dialog, no log on the server).
A column key is a step jid, or a legacy status when there is no flow line.

A card dragged out of the older history joins the working set here;
its old row is dropped so it cannot render twice.

The target step's entry rules, before the card moves on screen.

An open sheet on this task follows the move, or its Save (which sends
every field) would put the card back. The move is saved, not an edit.

The rendered order is the array order, so a positioned drop splices
the row beside its anchor; an append keeps the sort_order patch.

The walker's view of the card after the move. A step change can hand
the task to the step's owner, so the optimistic patch above is not the
whole story: the reported row replaces it.

Who the card went to, when the move handed it over. Read off the
reported row against the pre-move one; same names means no hand-off.

`tasks` read after the await is the pre-call snapshot, which is
exactly the list the optimistic patch produced; swap the row in.

A reorder is its own feedback: the card visibly sits where it was
dropped, and dragging it back is the undo.

A board move confirms itself with an undo: the card can land out of
sight and the handoff dialog is skippable. A sheet move does not: its
breadcrumb shows the step, and a toast would cover the sheet's Save.

A handoff or a stop also asks for the optional detail.

## BoardPage.moveBeside

The target names the landing column; a target outside the working set
(older history rows) keeps today's append-to-column behavior.

## BoardPage.syncGithub

Paint the first batch of new cards while the rest streams in.

loadAll owns the refresh, including the movesRef fence: an
in-flight drag keeps its optimistic state and the next poll
picks the synced values up.

## BoardPage.stepCard

Over unsaved edits the sheet asks first and nothing moves yet.

Focus follows only when it was on a row; typing focus stays in the sheet.
