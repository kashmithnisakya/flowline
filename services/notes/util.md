# util

Server-only helpers. Kept out of models.jac so that module stays free of
Python imports, client components import types from models, and a Python
anchor there would drag the wasm host into the browser bundle.

## minutes_since

Age of a now_iso() stamp. An unreadable or empty stamp reads as ancient so
that callers expiring a one-shot token fail closed.

## shift_day

`iso` shifted by `days` (negative for earlier), as an ISO day. Anything that
is not a full ISO day passes through unchanged.

## short_id

A short id for an item stored inside a node field (a checklist row).

## iso_day

`value` as a canonical ISO day ("2026-09-14"), or "" when it is not one.

## clean_tags

Task tags as stored: trimmed, no empties, first occurrence wins. Shared by
the task walkers and the GitHub import so no writer invents its own rules.

## page_bounds

Page arithmetic shared by every list walker: a 1-based page, a size clamped
to [1, cap], and the slice bounds. `page_size` 0 asks for the default.

## done_cutoff

The cutoff Done tasks fall behind, "" when history is not being trimmed.

## done_day

The day a task reached Done: `done_at`, or `updated_at` on rows written
before the stamp existed, and never earlier than the day it was created.

## moved_to_done

Done that moved here, as opposed to a task created already Done (a closed
issue filed by a GitHub backfill): that one is history, not throughput.

## ensure_tallies

Tallies and link fields for every project that has none yet (an empty
`tallies_at`): one full load per such project, once. Every counting or
listing walker calls this first; a stamped project costs one field read.
Done rows from before `done_at` existed get it filled from done_day, so
the pushed date predicates see them.

## ensure_history

The weekly history of every project that has none yet (an empty
`history_at`): one full load per such project, once, after its tallies.
TaskHistory calls this first; the writes keep it from then on.

## ensure_keys

The tasks table's sort keys (Task.keep_keys) for every project that has
none yet (an empty `keys_at`): one full load per such project, once. True
when it filled any: a pushed query in this request cannot see the fields
yet, so the caller pages the loaded rows instead.

## order_working

The cutoff Done tasks fall behind is applied in the store's query
(`done_at < cutoff` in the models readers), the same test as done_day
once ensure_tallies has filled `done_at` on every Done row.
Board order: the drag order the user arranged. Callers sort by jid first,
so ties stay deterministic across two requests.

## ensure_arrows

Arrows saved before #274 (Sep 27 2026) hold their GitHub label under
"trigger_label". Rename it to "github_label" once per workspace, stamped
on the box; every path that reads an arrow's label calls this first.
