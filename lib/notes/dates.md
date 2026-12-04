# dates

Client-side day helpers shared by the board card and the overview: today as
a local ISO day, whole-day distances, and a due date rendered as urgency
("Tomorrow", "3d overdue") instead of a bare date.

## todayIso

Local calendar day, not UTC: a task due "today" must not flip at 5:30 IST.

## prettyDay

"2026-08-07" -> "Aug 7"; anything that is not a full ISO day passes through.

## daysUntil

Whole days from `fromIso` to `iso`, negative when `iso` is in the past.
Rounded, so a DST hour in between does not turn 1 day into 0.96.

## dueTone

"overdue" (past, still open), "soon" (within two days), or "" (later, or
done). Done tasks never carry urgency: the date is history by then.
