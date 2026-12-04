# MoveMenu

Move to step, in route order: the step's forward transitions first, its
send-backs second, then every other column. Number keys jump by column
position. The card mounts it only while open, so a board of hundreds of
cards carries no idle menu roots.

## routeFrom

Where a card can go from `current`. Send-backs are outgoing transitions to
an earlier column, else the nearest earlier step that leads in; with no
transitions at all (legacy columns) the neighbouring columns stand in.

## MoveMenu

The trigger's classes and content: an icon on a card, a labelled
button in the task sheet. Both callers render the same element while
closed, so opening swaps nothing visible.

Menu content is portaled, but React still bubbles its
events to the card that owns it.

Land on the first row, the next step, so Enter moves on.
