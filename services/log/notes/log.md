# log

Daily-log walkers: day buckets under the Logs box and their entries.

---------------------------------------------------------------- daily log

## fill_day

A day written before its tallies: fold its backfill, key its entries and
count them, once. Answers them newest first, because a query later in this
request cannot see the new keys (a field write shows to the next request).

## fold_imports

A backfill from before batch lines wrote one "Imported from GitHub
org/repo #n" line per issue. More than IMPORT_FOLD_MIN of them for one repo
and status on a day become that day's batch line, as log_imports writes it.

## days_newest_first

The days in [since, until], newest first; two days on one date (a racing
first write) keep one order between requests.

## range_rows

Rows [start, start + size) of `days` (newest first), each day newest stamp
first. Whole days before the window are skipped on their counts and each
day in it answers only its slice. A short slice means the count drifted,
so that day is counted again and paged from what it loaded.

A recount can leave the day shorter than the offset.

## range_total

How many entries the days hold, from their counts (range_rows fills a day
not yet counted, so call it first).

## day_slice

Rows [offset, stop) of one day: from the store, or from fill_day's load
when the day was counted in this request or the store came back short.

## ListLogEntries.from_date

One page of the entries in [from_date, to_date], newest day first and
newest stamp first within a day, so a later page lands under the rows on
screen. `total` is the whole range, from the day counts. A `task_id`
keeps only that task's rows (the task sheet's history), before paging.

## ListLogEntries.start

A read never makes the box: no box, an empty page. The FIRST box only,
so a second box a racing first write left cannot report twice.

## ListLogEntries.task_page

A task's rows (the task sheet's history): one query across the range's
days loads them and nothing else, however many days the range spans;
they sort and page here in the range's order.

## log_totals

The Overview's log numbers: entries per week for the four weeks ending in
`monday`'s week (oldest first), per weekday of that week, and which days each
person logged on. Reads the days' tallies, never their entries.

Week bounds up front, for the same reason as task_totals.

## log_day

The log day for a date, made on first write.

## record_task_event

Board moves write the log now: append one denormalized row describing a
task event to today's bucket. Called from the task walkers.

## log_imports

Imported issues reach the log once per batch. A batch of one keeps its own
line (the task sheet's history shows it); a bigger one grows the day's
line for its repo and status, so a backfill of 1,400 issues is one row.

## import_line

"Imported 3 issues from org/repo", "closed issues" when they landed Done:
the sentence the log page folds single import lines into.

## note_import_batch

Grow today's import line for the batch's repo and status, or start it.

## sync_task_links

The move handoff arrives after the move row was written; refresh the
latest row for this task today so its links and note show in the feed.
