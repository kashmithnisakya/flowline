# lanes

Computed swimlane layout for the flow line viewer. Nothing is persisted: lane
= owner role, column = longest forward path (send-backs ignored, which makes
loops terminate), so it recomputes from live data and cannot drift. Wires are
elbows in the column gaps, drawn in screen px from the canvas's node rects.

## LANE_GUTTER

Label gutter on the left, column pitch, lane breathing room and the card
footprint height, in canvas px. The viewer draws the gutter at a fixed
screen width instead (LANE_LABEL_W), so lane labels never shrink.

Fan spacing for ports sharing a card side, the part of a gap kept off
the card borders, and the room each trunk in a gap claims. Screen px.

The zoom range of the lane view, shared by the viewer's fit and the
band growth below so the bands drawn are the bands fitted.

## shortHolders

First names, "Kasun, Nina, Priya +1", for a lane label that has to fit.

## laneLayout

`boxW`/`boxH` are the fit's inner box in screen px, 0 when nothing has been
measured yet; the bands grow into the height the fitted zoom leaves spare.
`zoomHint` is that zoom when the viewer has fitted, else it is estimated from
boxW and `gutterPx` (the fixed label gutter). Both clamp to the zoom range.

Column = longest forward path. sort_order is a topological order for
forward edges by construction, so one relaxation pass in that order
is exact.

Role lookups: color and holders, for the lane labels.

Lane order: owners that are not managed roles ("anyone", legacy free
text) first, where work enters; then the org's roles in the Roles
tab's order; unowned last.

The grid behind the px: column and row slot per step, reported so a
smaller rendering (the task dialog's) can lay the same grid out.

Two steps in the same lane and column stack; the lane grows.

The sub-line: holders for a role (warning tone when nobody), a
hint for the two synthetic lanes.

Pass two places the cards, because a band's height is only known once
the whole stack has been measured against the box.

The zoom the fit lands on, so the bands grow to exactly the height
that zoom draws into the box.

The card block keeps its own height and sits in the middle of
whatever the band grew to.

## laneFitCap

The highest zoom a lane fit may pick for a box `boxH` tall. Fitted bands
fill the box, so a one-row band is a fixed share of it; when that share
cannot hold a label chip beside a mid-detail card, the fit stays at low detail.

## laneGaps

Screen px between column c and c + 1: the zoomed pitch, but never less than
the trunks routed through that gap need, so a wire never runs behind a card.

## laneRects

Node rects in the lane view, screen px from the pan origin. Columns are as
wide as their widest name needs (up to MAX_NODE_W), so nothing truncates and
nothing spills into a gap; `total` is the columns' width for the fit.

## runBlocked

True when a level run at `y` between x0 and x1 would cross a drawn card other
than the two it connects.

## laneChannel

A clear level for a detour between x0 and x1: just above or below the
target's row first (the side facing the source), then the source's. 0 when
every candidate crosses a card.

## laneWires

One elbow per transition in SCREEN px, from the node rects the canvas draws
([left, top, w, h]). With `colOf` each trunk runs in the drawn gap between two
columns; without it `colGap` is assumed. Each entry carries d, arrow, and
label `anchors` for geometry.placeChips.

The drawn left and right edge of every column.

Every edge once, with the geometry it needs decided up front: which
side it leaves and enters, and which gap its trunk lives in.

Travel direction decides the sides, not send-back-ness: a back
edge can point at a deeper column when the flow forks.

A detour for when both rows are blocked: along `chanY`, with a
second trunk in the gap beside the target.

By default the trunk sits beside the source and the run
follows the target's row; when that row has cards in the
way and the source's row does not, the trunk moves across.

Fan the ports: every use of one card side, ordered by where the other
end is (outgoing before incoming on a tie), spaced PORT_STEP apart.

Direction in the sign: positive outgoing, negative incoming.

Spread the trunks that share a gap across its inner width, rightward
travellers first then leftward, each by source y.
A use is edge index * 2, plus 1 for a detour's second trunk.

Seeded outside the branches: a name first assigned inside an `if`
is block-scoped in the compiled JS.

The run is only a gap long, so between two tall cards the
chip has to clear their top or bottom edge instead.

Beside the trunk first (rightward on the source side,
leftward on the other, so a two-way pair parts), then the
two horizontal runs. The trunk anchor also carries its span
and start, so the canvas can slide it along the source band.

Same column: straight vertical between the facing edges.
