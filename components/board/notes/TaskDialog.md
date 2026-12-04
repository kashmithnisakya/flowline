# TaskDialog

The task sheet: a right-side Radix dialog (full screen below sm) with the
route, title, the properties in use, the AI review, notes, checklist and travel
so far. The page owns the form dict and UpdateTask overwrites every field, so
every property goes out on Save. Modal unless the page opts into `beside`.

## PRIORITIES

A legacy status column's colour, by the kind its status maps to.

Targets whose letter keys belong to a select or menu, not the sheet.

Fields compared with the opened copy to tell whether Save is worth showing.
`status` is not among them when the page moves at once (onMove).

A hidden field's chip: [field, label]. A row shows once it has a value.

## TaskDialog

The board's columns, as parallel key/label lists: a column is a
flow line step (keyed by its jid) or a legacy status (keyed by itself),
so the sheet always offers exactly what the board shows.

The flow line: step colours, transitions for the Move menu and the
breadcrumb, and the lanes picture at the foot of the sheet.

Sub-issue family of the open card, resolved by the caller from rows it
already holds. onOpenTask jumps the sheet to another card of the family.

The open task's id; without one the checklist and history stay hidden.
The sheet loads the task's notes and checklist itself (GetTask, a list
row carries neither) and hands the view to `onLoaded`, which seeds the
page's form notes. Checklist edits write at once, not on Save, and each
reports the task view to `onChecklist` so the page's row keeps count.

Move now (the board): the sheet's Move menu calls this with a column
key. Without it a pick only sets the Step field, applied on Save.

The task's created_at, the start of its travel history, and a key that
changes when the task does (its updated_at) so the history refreshes.

The linked pull request's GitHub state (open, draft, merged, closed).

Beside the page (md+): no scrim, the page stays usable. Only for a page
that guards unsaved edits through switchLabel; topAnchor names the
element whose bottom edge the sheet starts at.

The page wants to open something else over unsaved edits: the footer
asks, onSwitch(True) saves first, onSwitch(False) discards, onStay keeps.

Which repo a new issue goes in when the project tracks several. Notes
open rendered once written; pendingAction marks which button started
the shared `saving` flight. topPx and rightPx fit the sheet between the
app header and the right edge of <main>, so a docked column stays clear.
`checklist` and `detailsFor` (the task whose notes and checklist are
loaded, "" while GetTask is out) are the sheet's own; `failedFor` is the
task whose load failed, and `loadRef` drops a late answer for a task
the sheet has since left.

Optional rows revealed by their chip while this task is open, and the
form as it opened (notes arrive with GetTask), for the Save footer.

The open task's notes and checklist, one GetTask.

A checklist write reports the task's fresh view: the items stay here,
the view goes up so the page's row shows the new counts.

An AI run settled: fetch the task again so the page's row drops its chip.
Only the row goes up; the form keeps whatever is being edited.

The anchor moves when the page above it reflows (a filter chip wraps
the toolbar), so every render re-reads it; writes only on a change.

The unsaved-changes question takes focus so a key or a click on a card
is answered where it was asked; once answered, focus returns to the sheet.

A stale pick from a previous project must not reach the walker.

An existing task's notes and checklist come from GetTask; until they
are in, Save stays off, or it would write empty notes over the real ones.

The columns' colours and where this task stands on the route.

Under the Step row: which step of how many, who owns it, and who on
this project holds that role (the person a move would hand to).

A row shows when its field holds a value or its chip was pressed.

Worth a footer: a field differs from how the sheet opened. The notes
compare against what GetTask loaded, and a sheet whose page moves at once
has no pending step.

M opens the move menu only for keys the sheet itself receives: React
bubbles portalled select, menu and popover keys here too, and a select
trigger takes letters as typeahead, so those keys are left alone.

Keyboard users land back on the card they opened, when the page has one.

Escape answers an open unsaved-changes question with "keep editing". In
a field outside the sheet (the board's title filter) it is that field's.

Beside the page only at md+: below that the sheet covers the board (full
screen on phones), so it traps focus like any modal. viewW re-renders
this on a resize.

Only Close, Cancel, Save and Escape close it. A click on
the page goes to the page, which asks before it swaps.
