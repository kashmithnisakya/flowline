# FlowCanvas

The flow line as a diagram: step nodes over SVG transitions, purely
presentational (positions, zoom and pan come in as data, every gesture is the
page's). Everything is laid out in screen px from canvas px times the zoom, so
text never shrinks: the zoom picks how much a node shows instead.

## EDGE_EDITOR_H

The AI chip's drop below a card: its 22px and a 6px gap.

A card around its words: padding and border (26), icon and gap (22).

Below this zoom the transitions keep their lines but drop their words:
at a whole-line overview the chips would bury the steps.

## MEASURE

Measured text widths, keyed by font and text. Cleared once web fonts load.

## textWidth

Width of `text` in screen px for a CSS font shorthand. A canvas measures it;
without one a per-character estimate stands in. Local to this component: a
window-touching helper imported from another module is not exported.

## bandAnchors

Label anchors kept inside the source lane's band ([lo, hi] for a chip's
centre). A trunk anchor ([5] and [6] its span, [7] its start) becomes spots
along the part of the trunk inside the band: below or above the card row.

## edgeFields

A drawn transition's stored fields, the edge editor's starting draft.

## FlowCanvas

The selected transition's draft: label, carries, trigger, github_label.

Lane view bands from lanes.jac. Non-empty flips lane mode: elbow wires,
a fixed label column, and `live` holds the computed lane positions.

Column per step from the same plan, and the label gutter's screen width.

First task titles per step, shown on nodes above the high-detail zoom.

Receives the drawn node rects and the drawing's extent (chips included),
so the page hit-tests and fits exactly what is on screen.

The lane whose label is under the pointer: its steps stay, the rest
fade, so one role's touchpoints read without a click.

Widths are measured on a canvas; once the web fonts arrive, measure
again so chips fit their real text.

What each card's words need (StepNode's anatomy): the name; above LOW
detail the count line too, and in flow mode the owner's.

The SVG covers the drawing; a little slack keeps arrowheads and chips
that sit past the last node inside it.

The lane label column covers the left of the drawing at the fitted pan;
a chip placed under it would be hidden. It carries no 6px margin.

The lane band each step sits in, in screen px, so a chip prefers the
band its wire leaves from.

+1 is above a flat stretch of wire and right of a steep
one. A one-way chip prefers that side; a two-way pair takes
the side its own curve was parted to, so the two labels
land on opposite sides.

Chip text and width, then one placement pass over every chip.

A transition that moves work on its own says so after its words.

The selected transition, so its label editor can be drawn over the
canvas. Tracked with a bool: len() on a dict is undefined in JS.

The editor opens below the arrow, lifted as far as it must be to stay
inside the viewport: the canvas clips what overflows, Save included.

And kept clear of the sides: the popover is centred on this x.

Lane bands and labels in viewport px: the bands follow the pan, the
label column stays pinned to the left edge.
