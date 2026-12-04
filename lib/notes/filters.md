# filters

Saved board filters on the client: the stored form (only the keys set
away from their default, as the server keeps them), a comparable key and a
one-line summary of a set, and this browser's copy of the account's board
filters, which paints the first frame before the board's first page lands.
`defaultProject` is the project a page opens on when none is picked.

## filterValue

A key's value in a stored dict, or the key's default when it is not set.

## trimFilters

Every key's value to the stored form: defaults and empty values dropped.

## defaultProject

The project the board and the flow line open on when none is picked: the
earliest-created active one, the server's `default_project` rule (stable
passes: jid, name, then created_at as the primary key). "" without one.

## filterKey

One string per filter state, in key order, so two dicts compare as
strings ("" is no filter at all).

## filterSummary

What a set filters on, in words: "Platform · High priority · Done hidden".

## readBoardFilters

This browser's copy: {"ok", "filters", "set", "name"}, "ok" False when there
is none. A session change clears it with the other session keys.

## keepBoardFilters

Keep the account's filters in this browser.
