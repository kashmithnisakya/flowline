# overview

flowline - Overview: four figures, what needs someone now beside done per week
and people, then a quieter History. A workspace with nothing to count gets a
first-run checklist instead; the impl annex documents each read.

Implementations for the Overview page.

## LOADS

Reads in flight, by name. A remount (the page used to mount twice on a
full load) awaits the first mount's request instead of sending its own. A
dict cell, so a function never rebinds a glob.

## cachedShape

The panels' shape on the last visit (the day chart, rows per worklist
group, project and people rows), so the first-load frame reserves the
same space the loaded page will take.

## lastOf

The last `n` of a week series, oldest first.

## OverviewPage

Every number on the page, counted over the whole history. None until
the snapshot lands: a models obj cannot be constructed client-side
(it crosses the wire as plain data), so the render guards the reads.

Digest snapshot slices, kept as dicts: typing them as the walker's
objs would pull services.insights.insights types into the client bundle.

Open work sorted by due date, for due this week and per-project overdue.

Tasks that entered Done this week, per local weekday.

The workspace view: the flow line (row pills, checklist) and GitHub.

The charts over time, scoped by their own filter row. A refetch
keeps the last render on screen instead of a skeleton.

The last unfiltered history, for Done per week: the History filters
do not move that chart.

The snapshot flags overdue by the server's UTC day; this is that day,
so the page can tell which of its rows the snapshot already counted.

Weekly counts, oldest first, four weeks ending in this one. Guarded
with len(): the list is empty until the counts land.

Early means nothing to count: no task yet. The checklist then stands
in for the body; later it joins the side column while no card has
reached Done.

---- Needs someone now: each task sits in the first group it qualifies
for, and `flagged` collects the ids the snapshot's attention_total counts.

Late by the server's day, due today by the viewer's. A review
due today stays in Waiting on review.

The snapshot's blocked list is complete; its attention page is not.

Everything late past the attention page, most overdue first, before
any other group can claim it.

The review's own due date, else the task's; the reviewer's avatar,
else whoever holds the card while it waits.

Soonest due first, undated last; the sort is stable, so ties keep
the snapshot's longest wait first.

A page that ends inside this week may have left some due tasks out.

Flagged tasks the page holds no row for: overdue past both reads.

Each row's step pill, from the task when the page holds it.

---- The four figures, then tasks that entered Done per day (History).

---- Projects and people.

Overdue per person, off the due list: late work leads that list, so a
page that ends still late means some were cut ("3+").

Remember the panels' shape once every read has landed, for the next
first-load frame. Placed after those locals: an effect's deps are read
where it is called.

---- First run: every item from state the page already read.

CreateTask needs an active project, and the board sends a workspace
without one to /setup, so the item asks for a project first.

Past the early page the checklist is an extra side panel, shown once
the workspace read lands (so no item flips on arrival) and only while
a required item is open and no card has reached Done.

Layout follows the width the page is given, not the viewport: from
60rem the worklist sits beside done per week and people.

History's panels: `pending` is the first-load frame, shaped like last time.

## OverviewPage.fetchSnapshot

Two weeks of log back-story so a blocked move's reason is still in the
window. Untyped on purpose: typing the report would pull
services.insights.insights objs into the client bundle.

## OverviewPage.loadAll

A retry with figures already on screen keeps them; only an empty page
shows the frame.

Blocked and Review rows already sit in their own groups, so the
quiet list keeps only the rest of the snapshot's aging entries.

Every task hangs under a project, so the tallies add up to all of them.

The page shows the failure panel itself; no toast on top of it.

## OverviewPage.loadDue

Open work by due date, so a page of 100 starts with what is late and what
is due soon. Done rows are skipped on the page, so one day of them is enough.

## OverviewPage.loadShared

The workspace view (shared, cached a minute): the flow line for the row
pills and the checklist, its template, and the GitHub connection.

## OverviewPage.loadHistory

A reply for a filter the user has already left is dropped.

"Added this week" and Done per week are across every project: the
latest unfiltered history, kept across filters (no second walker).
