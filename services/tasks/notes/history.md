# history

The tasks table's history scopes, paged in the store. Scope, filters and sort
are picked per request, so the query is assembled from the parts a graph
reference compiles to (jaclang.lib.jaclib) instead of one literal per
combination. Every field it names is fixed in this module.

## SORT_FIELDS

The table's sort columns and the Task field the store orders each by.

## HistoryBase

Where a history query starts: the Projects box (every project), one
project, or one member (back over AssignedTo), and the predicates every
task it answers must meet.

## Column

A board column as the disjoint task sets it holds, each a predicate list.

## part_count

How many tasks a part holds. A graph reference under len() is a count in
the store only without a signed-in caller on jac 0.37.21; for a tenant it
loads the matching rows (jaseci-labs/jac#9416), so callers count only
under a filter, where the tallies cannot answer.

## part_window

Rows [start, stop) of one part in `order`.

## field_order

The order a sort answers in, the unique row_key breaking ties: the same
as a Python sort by row_key and then by the field, reversed or not.

## sorted_window

Rows [start, end) across disjoint parts in `field` order. One part pages
in the store; several each answer their first `end` rows, merged here.

## board_columns

The board's columns in order (canvas x, then sort_order), each with the
tasks the board places there: its own step, and in the first column of a
kind the tasks with no current step whose status maps to that kind (a kind
the flow line lacks goes to the first column). No flow line: the statuses.

## column_window

Rows [start, end) in board column order (reversed when `desc`), cards in
board order within a column. Each column answers at most the rows the page
still needs past the offset; a column that answers fewer is whole, so its
size comes off the offset. No count: the cost is the page's end.
