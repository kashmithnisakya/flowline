# insights

Deterministic workspace insights: the Snapshot every assistant answer is
built on, exact answers for the Overview, no LLM here. NEVER nest `root spawn`
in this module: a nested walker's reports come back EMPTY and leak into the
outer walker (jac 0.35.1). Everything traverses `[root-->]` directly.

------------------------------------------------------------------ view objs

--------------------------------------------------------------- date helpers

------------------------------------------------------------- gathering defs
Each takes the caller's root and traverses it directly. No walker spawns.
Every queue here is open work, so the readers load the open tasks and the
Done tasks of the period; the all-time totals come from the tallies.

------------------------------------------------------------------- assembly

--------------------------------------------------------------------- walker

## ACTIVE_STATUSES

The newest log lines a snapshot carries; the counts cover the period.

## Snapshot.generated_at

Everything the assistant is allowed to know, in one prompt-sized object.

## _days_between

ISO dates are lexicographically ordered, so plain string compares work for
range checks. Day arithmetic goes through the ordinal below.

## _ordinal

Rough day ordinal from an ISO date. Only ever used for differences within a
few months, where month-length drift does not change the story.

## _reasons_between

The same from the store: one query per blocked task for its Blocked lines
in [since, until], the latest stamp winning. No blocked task, no read.

## _blocked_items

The three queues the Overview and the assistant both read. Each takes the
open tasks and the names already gathered, so callers read the graph once.
Blocked rows come out in the attention order (soonest due first, ties by
jid) so a capped list still covers the attention list's blocked prefix.

## _review_items

Longest-waiting first; negative key because .sort takes no reverse here.

## _aging_items

Open tasks untouched for STALE_AFTER_DAYS, longest-idle first.

## _overdue_items

Open tasks already past their due date. Assistant-only: the Overview shows
the overdue count from task_totals, not the list.

## build_snapshot

Gather the whole workspace into one object. Root-scoped; the only write
is the one-off tally fill.

The period's log from the store: its counts from the days' tallies,
and only the newest ACTIVITY_LINES lines, oldest first for reading.

## OverviewData.counts

Exactly what the Overview renders. The three queues are the only
Snapshot slices the page uses; the rest of a Digest is assistant-only.

## OverviewSnapshot.monday

The whole Overview in one call. The open tasks and this week's Done
are read once and every panel is computed from them; Done per week
comes from the projects' weekly counts, so the page costs one round trip
and never loads the history. The three queues are capped at
`attention_size`, in their own order.

## OverviewSnapshot.build

Same tiebreak as ListTasks: sorts are stable, so the jid pass
underneath the real key keeps paging deterministic.

## Digest.from_date

The workspace snapshot. Bare (JWT-required) like every walker here: a
:pub walker would run anonymous callers on the shared guest graph.
