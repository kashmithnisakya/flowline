# AssignMenu

An assignment cell: the current picks as plain text, a checkbox menu to
change them. Toggling several is one save: the menu commits when it closes,
and the caller offers the undo. Values the menu does not list (an archived
project someone is still on) ride along untouched.

## sameSet

Same members, order ignored: a menu that only reordered has nothing to save.

## AssignMenu

The draft stays on screen while the save is in flight, so the cell
never flashes back to the old value between close and answer.
