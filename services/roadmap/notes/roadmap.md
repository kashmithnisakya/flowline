# roadmap

The roadmap's one read: every task with a start or due date that touches
the window, earliest first.

## ROADMAP_MAX_ROWS

How long a Done task stays in the board's working set.

## RoadmapData.from_date

The tasks whose span overlaps the window, with that span (`starts` /
`ends` index-aligned with `rows`), plus the open tasks with no dates.
`counts` is the line bar's: the working set per step, dated or not.

## line_counts

The line bar's numbers, by the board's rule: open plus recent Done on each step
(each status, with no flow line), so the two pages never disagree.

## task_span

A task's place in time: its start and due dates, each falling back to the
other. ["", ""] when neither is set.

## RoadmapSnapshot.from_date

One project's roadmap for [from_date, to_date], at most
ROADMAP_MAX_ROWS rows; a foreign or unknown project reads empty. A bad
window reads as two weeks back to eight ahead. Only open tasks and the
Done tasks whose dates touch the window are loaded, never the history.

## RoadmapSnapshot.plan

`open` is the project's open tasks; its Done candidates are read
workspace-wide and kept by their project link. No project, no rows.
