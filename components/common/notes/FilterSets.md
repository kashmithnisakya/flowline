# FilterSets

The board's saved filters: a menu beside the title that names what is on
screen (a saved set, that set marked edited, or a custom or empty view),
switches between the sets, and saves, renames or deletes one. Its writes go
straight to their walkers; the board owns the filters themselves.

## FilterSetMenu

The first load: no sets yet, so the trigger names what this browser saw.

`naming` is "new" or "rename" while the name dialog is open; the set a
rename or delete acts on is held by id from the moment it is asked for.
`asked` is the dialog an item asked for, opened once the menu has closed
and handed focus back to its trigger (earlier, the menu's unmount pulls
focus out of the dialog, and closing the dialog has nowhere to return).

The set the filters came from, and the set they equal right now (that
one first, else any set with the same filters).

One SaveFilterSet for a new set, a rename and "save changes": the
reported set goes to the page, a refusal to the dialog (or a toast).
`save` gives the refusal's text ("" when it went through), so the dialog
that asked decides whether to close without reading state it just set.
