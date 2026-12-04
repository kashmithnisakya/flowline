# geometry

Canvas geometry shared by FlowCanvas and the flow line page impl, in ONE
module so hit-testing and drawing cannot drift apart. Positions persist in
canvas px; everything drawn is in SCREEN px (position times zoom), so text and
strokes keep their size at every zoom and only the layout scales.

## NODE_W

The footprint a step claims in canvas px. What is drawn inside it is
sized in screen px by the zoom's detail level, see nodeRects.

Below LOW a node shows its name; up to HIGH also count and kind;
above HIGH the first task titles as well.

Node anatomy in screen px.

How close to a drawn border counts as grabbing the port, screen px.

## stepXY

The position a step is actually drawn at: its live override, else persisted.

## nodeTitles

The first task titles a node shows at high detail, and whether "N more"
follows. Shared so the page's hit test sizes nodes as the canvas draws them.

## nodeRects

Screen rect [left, top, w, h] of every step, relative to the pan origin.
`ox` shifts x (the lane view's fixed label gutter); `footH` is the canvas-px
footprint height the box centres on. `need` is the width a node's text wants:
a node grows to it while it stays clear of the nodes beside it.

A flow card adds its owner's row; a lane's card has the lane to say it.

Split the gap to any node on the same band evenly, so two
growing neighbours can never meet.

## hitRect

Which drawn node is under a pan-origin screen point, and whether the point
is on its border strip (the wire port). Last in `steps` order wins.

## link

The curve between two screen rects, leaving and entering through the borders
that face each other along the dominant axis. `twoWay` parts an A to B / B to
A pair by a fixed screen offset; `shift` reports the side it took (-1 or 1).

Everything the branches write starts here: a first assignment inside
an `if` is block-scoped in the compiled JS.

The stroke stops at the arrow's base so the round cap cannot poke out.

## cubicAt

Point and unit normal on a cubic [x0 y0 x1 y1 x2 y2 x3 y3] at t.

## polySamples

Points every ~12px along a polyline [x0, y0, x1, y1, ...], so a chip can
tell when it would sit on top of another wire.

## placeChips

Put each label chip beside its own wire, clear of nodes, chips and wires.
Anchors are [x, y, |nx|, |ny|, pref] (the wire's normal there); a chip steps
up (+) or down, right (+) or left, far enough to clear that slope. The
cheapest candidate wins; on the wire itself is the last resort. Sets cx/cy.

A two-way pair has the least room (its partner wire runs alongside),
so pairs choose first and everything else fits around them.

Rise over run of the wire as seen from this axis, and
the extra offset that slope forces on a chip this size.

Distance from the wire is what makes a label read as
someone else's, so every extra px costs, and a steep
lean is not worth trying at all.

Cheapest first (a stable sort keeps the preference order on ties),
so the first spot that pays nothing beyond its own cost is the best.

Crowding a node's or chip's margin costs by area. Covering its
words outright outranks everything; leaving the source lane
costs about as much as sitting 5px deep in a margin.

Across the partner wire a label reads as the partner's, and
over any other wire it hides it, so both beat a step outwards.
