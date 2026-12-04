# needsRows

The Overview worklist's rows and groups, plain data for NeedsYou to draw, and
the small count helpers they share with the page. Pure, pinned client.

## relDay

A due date as the worklist reads it: "today", "tomorrow", a weekday later
this week, a date after that, or how many days it is late.

## sinceDay

When a blocked task stopped: "since today", "since yesterday", else a date.

## plainLine

A blocked reason's first line as plain text: move notes arrive as markdown
with a "**2026-09-15:**" stamp in front.

## stepChip

The pill a row shows: the task's own step, else the first step of its
status's kind by the legacy status (a task need not have a step).

## workRow

One worklist row; the note, flags and step are filled in by the caller.

## withBlocked

Fills in a blocked row: its reason from the snapshot's blocked list
(`info`), then a red due date when late, else the day it stopped.

## withReview

A review queue entry's context (reviewer note, PR, avatars) on a row, so a
review that turns late keeps it in Overdue. `held` is the task, if read.
