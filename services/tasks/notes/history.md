# history

The tasks table's history scopes. Scope, filters and sort are picked per
request, so a query is a list of predicates over a Task's fields and an order.
neojac's store answers rows by their ids and has no query language, so the
predicates are applied here, in memory, to the tasks the base reaches. Every
field a predicate or an order names is fixed in this module (text_of,
number_of).

## SORT_FIELDS

The table's sort columns and the Task field each orders by.

## QPred

One test of a Task's field: `value` for a text field, `number` for one of
NUMBER_FIELDS.

## HistoryBase

Where a history query starts: the Projects box (every project), one
project, or one member (back over AssignedTo), and the predicates every
task it answers must meet.

## Column

A board column as the disjoint task sets it holds, each a predicate list.

## by_field

The order a sort answers in, the unique row_key breaking ties: a sort by
row_key and then, stably, by the field, reversed or not.

## sorted_window

Rows [start, end) across disjoint parts in `field` order.

## board_columns

The board's columns in order (canvas x, then sort_order), each with the
tasks the board places there: its own step, and in the first column of a
kind the tasks with no current step whose status maps to that kind (a kind
the flow line lacks goes to the first column). No flow line: the statuses.

## column_window

Rows [start, end) in board column order (reversed when `desc`), cards in
board order within a column. A column that holds no more than the offset
comes off the offset whole.
