# taskFacts

What a board row says about a task, as text: the due date as a person
says it, the reason line a blocked or overdue task carries, and whether the
task is late. Shared by the desktop cells and the phone meta line.

## dueWords

Today, tomorrow, a weekday within the week, else a short date. Overdue
says how late; Done says nothing (history owns it).

## leadNote

The note's first line without markdown or a move's date stamp
("**2026-09-14:** needs a device"); "" unless stamped or `anyLine`.

## alertLine

The red line under a row: why a blocked task stopped, or why a late one
is late. "" when the task is neither.
