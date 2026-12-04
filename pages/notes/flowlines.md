# flowlines

flowline - Flow line page (/flowlines): the project's header, the template
picker, then one framed diagram with a single toolbar, View or Edit, Flow or
Lanes. Drag pans, ctrl or cmd + wheel and pinch zoom, F fits. Phones open on an
ordered step list. Validation is advisory and never blocks saving.

Implementations for the Flow line page. Loaders and mutations reload through
GetFlowLine rather than patching local state: the walker is the only place the
prev/next truth lives. Zoom and pan go through zoomTo/applyPan, which keep a
piece of the drawing in view whatever the gesture.

## BLANK_STEP

The board's task form, so the dialog opened from the panel is the
board's dialog with the board's fields, not a second shape of task.

Step kinds whose task dialog offers the reviewer fields, as on the board.

The step sheet sits over the canvas's right side at this width (27.5rem).

How far past a frame edge a pan may carry the drawing's edge, in px.

## FlowLinePage

The org's roles and roster, for the Lane view's labels and the
task dialog's people.

Viewer projection: "flow" renders the hand-drawn positions,
"lanes" a computed swimlane layout (lane = owner role, column =
flow depth). Persisted per browser; editing always uses flow.

The project on screen, one always: lib/project's pick, shared with
the sidebar and the other pages. "" until the default is known.

The first read produced nothing: the page says so itself, with a
retry, rather than offering the template picker over a real line.

The selected transition's draft (label, carries, trigger,
github_label), re-seeded from the edge on every selection.

Deleting the whole flow line confirms in a dialog that spells out
what goes and what stays.

The same dialog, asked by Templates: this line goes before a new one.

Add step opens a naming panel first: the step only exists once the
user has called it something, never as a placeholder card.

A dragged step's live position, canvas px, for this drag only.

Clicking a step outside edit mode opens its work.

Which step the panel is on, live, for checks after an await.

A row in that panel opens the BOARD's task dialog, driven from
here: same form dict, same walkers, so the two never drift.

Screen-px offset of the drawing's origin inside the viewport.

The canvas viewport's inner box, measured in the fit's layout
effect; the lane layout grows its bands into the spare height.

Phones: below 640px the page opens on the step list, and the
diagram is one tap away.

First task titles per step for the high-detail zoom, read off
the flow line with its counts.

Mirrors of zoom and pan for native listeners and quick repeats.

The zoom the last lane fit landed on (the bands grow for it), and
the zoom and pan of the last fit, to tell whether anyone moved since.

Setup's "Draw my own" lands here with start=blank: open the empty
designer, not the template picker. Setting it on each mount is safe.

Fit when the visible area changes: first load, a new step count, a
view flip, the edit column appearing, or a resize. Not when the step
panel opens: it floats over the canvas instead of taking its width.

A resize refits through measureBox. Late web fonts widen the measured
names, so they refit too, unless the view was moved since the last fit.

Phone or not, from the same 640px breakpoint the layout uses.

A project picked anywhere else (the sidebar) redraws this page.

Wheel over the canvas: ctrl or cmd (and trackpad pinch) zooms around
the pointer, a plain wheel pans. Native and non-passive, so the page
does not scroll or zoom underneath.

Keys: F or 0 fits, + and - zoom, Space held turns a drag into a pan,
Esc closes the task panel. Never while typing or while a dialog owns
the keyboard; on the CAPTURE phase so Radix has not closed it yet.

Phones show the list unless the diagram was asked for; editing always
needs the diagram.

The lane projection, the SAME plan the fit measured (box size included),
so the bands drawn are the bands fitted.

Roles the line names as owners, for the heading's summary.

The org's roles and who holds them, for the key row's Roles popover.

The task dialog offers exactly the steps the canvas shows, left to
right, which is the order the board builds its columns in too.

The key lists only the kinds this flow line uses, in kind order.

Advisory checks. All plain BFS over the views already in hand.

The diagram fills the window below the head, toolbar and key.

## formOf

A step as the inspector's form.

## FlowLinePage.boot

The workspace lists and the flow line go out together; neither waits.

No stored pick: the server opened on the default project, so name it
(the pick's event then finds it on screen). A pick that is no longer
active is replaced, and its event reloads the line.

The project it starts on and the rows `loadShared` gives are held in
locals, and the pick is on `pickedRef` as well: state written here is
not readable again before the page is drawn.

## FlowLinePage.loadShared

Projects, roles and roster feed the filter, the lane
labels and the task dialog; the diagram loads fine without them, so a
failed read stays quiet. The flow line's name rides in the same view.
Gives the projects it read, for `boot` to check the pick against.

## FlowLinePage.reload

With a line on screen a toast is enough; with nothing, the page
shows its own failed card and retry.

## FlowLinePage.retryLoad

Everything again, projects and roster included: the first read failed
with them, and the card stays up (Reveal keeps its content) meanwhile.

## FlowLinePage.peekStep

Clicking the open step again closes the panel.

## FlowLinePage.refreshPeek

A page at a time from the server, which owns the placement rule. Quiet
on purpose: a save refetches through here without flashing skeletons.

## FlowLinePage.loadTitles

The titles a close zoom shows ride on the flow line itself, two per
step with work on it, so reaching that zoom makes no request; the
count on the node says the rest.

## FlowLinePage.revealStep

The sheet covers the right of the canvas; slide the diagram just
enough that the step it describes stays in view beside it.

## FlowLinePage.mappedStatus

Nothing here learns what a step is: the kind maps to the legacy status
every other surface still keys on.

## FlowLinePage.openTask

A task with no step of its own landed here by kind, so the panel's
step is the honest answer for the dialog's Step select.

## FlowLinePage.replacePeekRow

A checklist write reports the task's fresh view; the panel row takes it.

## FlowLinePage.absorbDetails

The sheet's GetTask hands the open task's notes to the form.

## FlowLinePage.setTaskField

A computed key does not survive a dict-literal spread.

## FlowLinePage.saveTask

The counts on the nodes come from GetFlowLine, the panel from
ListStepTasks, so a save has to refresh both.

## FlowLinePage.lanePlan

The Lane view projection, recomputed on demand so the fit math and the
render can never disagree. Editing and the phone list draw no lanes.

## FlowLinePage.addStep

Open the naming panel; nothing is created until the user commits a
name of their own.

## FlowLinePage.commitName

Enter auto-repeat fires faster than the walker round-trips, so the
in-flight latch lives on a ref.

Drop the new card at the left edge, under the lowest existing one.

SaveStep reads empty as "keep", so a lone space clears the field.

## FlowLinePage.deleteStep

First click arms, the second one deletes.

## FlowLinePage.selectEdge

Seeding the draft from the edge is what makes the editor an edit
rather than a retype.

## FlowLinePage.commitEdge

Every field goes together and an empty one clears, which is why this
goes through LabelTransition rather than re-drawing the arrow.

## FlowLinePage.selectStep

A drag ends with a click on the node it started from; the drag stamps
that click to be ignored.

A click while armed means "flow into this one"; otherwise it selects.

## FlowLinePage.editStep

The step sheet's Edit button: the same step, in the inspector.

## FlowLinePage.openTemplates

A template only lands on an empty line (ApplyTemplate refuses otherwise), so
a line with steps confirms its deletion first; the picker follows from there.

## FlowLinePage.clearCanvas

A drag whose press and release land on different elements clicks
their common ancestor, the canvas, so the stamp is honoured here too.

## FlowLinePage.setField

Copy, then subscript: a dict-literal spread freezes bound inputs.

Kind, color and owner commit on pick; the name commits on blur.

## contentBounds

The diagram's footprint in canvas px: [minX, minY, maxX, maxY].

## laneTotal

Width of the lane columns at zoom z, with the text widths for its detail.

## laneWidthZoom

The largest lane zoom whose columns fit `availW`. Column width only grows
with the zoom, so a bisection finds it.

## FlowLinePage.drawnRects

What the canvas drew last render; before the first one, the plain layout.

## FlowLinePage.panRects

The node rects the canvas draws at zoom z, in pan-origin screen px, with
the text widths it measured last.

## FlowLinePage.contentBox

The drawn nodes at zoom z, in pan-origin screen px: [x0, y0, x1, y1].

## FlowLinePage.applyPan

Pan only as far as there is drawing to see. On an axis where the whole
drawing fits, it stays where the fit puts it (centred, or the lanes at
their origin); where it overflows, its far edges stop at the frame.

Label chips hang past the outer nodes; the last render measured by
how much, as the fit does.

The lanes start at the label gutter, where the fit leaves them, and
keep PAN_MARGIN past their last card so it never meets the frame.

## FlowLinePage.panAxis

One axis of applyPan: the drawing spans lo..hi before panning and the
frame v0..v1. A drawing that fits is centred, or held at the origin
when `pinned` (lanes, whose bands are their own edge, so no margin);
a larger one keeps both of its edges at or past the frame's.

## FlowLinePage.zoomTo

Below this the lane bands get shorter than a card.

The canvas point under (sx, sy) stays put. The lane label gutter is
fixed px, so it stays out of the scaling.

Lane columns widen to fit their names, so they do not scale evenly:
anchor on the step nearest the pointer instead of the origin.

## FlowLinePage.measureBox

Assigned only on a real change: the fit's layout effect is keyed on
these two, so an unconditional write would never settle.

A new frame size moves the bounds: keep the pan inside them.

## FlowLinePage.fitZoom

Lanes: the widest zoom whose columns fit beside the label gutter,
no taller than the bands at their natural height. The bands then
grow to fill the box at exactly this zoom (lanePlan's hint).

Label chips hang past the outer nodes by roughly the same screen px
at any zoom, so the last render's overhang is reserved around it.

The hand-drawn line stops at 100%, past which its nodes only grow
emptier.

A card grows past its base width to fit its badge and owner, which
the span above cannot see, so shrink until the drawn box fits.

Centre what fits; a drawing wider or taller than the box starts at
its first step instead of its middle.

The overhang at the new zoom is only known once it is drawn: fit once
more on the next frame with those margins.

## FlowLinePage.onWheel

Trackpad pinch arrives as ctrl + small deltas; a mouse wheel notch
is about 100, so both land on a sensible step.

## FlowLinePage.onKeyDown

Held Space turns any drag into a pan, even one that starts on a step.

## FlowLinePage.pointerXY

Canvas px under the pointer: the surface sits at the pan offset and
positions scale by the zoom.

## FlowLinePage.beginDrag

Floating controls over the canvas keep their own pointer.

A second finger: whatever the first one started becomes a pinch.

The border is the port: dragging off it draws a transition.
It also closes an open New step panel, which shares `form`.

Empty canvas, or any press in view mode: it becomes a pan once it moves,
and stays a click (open a step, clear a selection) if it does not.

## FlowLinePage.moveDrag

Capture only once it is really a drag, so a plain click still
reaches the step under it.

The ref carries the authoritative position: a release can beat React's
state flush.

## FlowLinePage.endDrag

Released on empty canvas: stay armed so a click can finish it.
