# CommandPalette

⌘K palette: jump to a page, run an action, reopen a recent task or find one
by title. Pages match on keywords as well as labels; tasks are searched on the
server (ListTasks with `q`) once the query has two characters. NAV_PAGES and
PageIcon are also the sidebar's and the tab bar's, so every list agrees.

## WORKSPACE_TABS

`active` for the Ask row, which moves down as task results land.

## matches

Every whitespace-separated term of the query appears in the label or keywords.

## modKey

Mac keyboards say ⌘; everything else says Ctrl.

## readRecent

Recently opened tasks as [{id, title, project}], newest first.

## PageIcon

The 16px outline icon for a page, action or row. Unknown names draw a task.

## CommandPalette

The query the loaded rows answer; the list shows "Searching…"
while it lags the box. A ref carries the latest query into the
timer so a slow answer to an old query cannot overwrite a newer one.

A query whose Enter came before its task search answered.

Reset the query each time the palette opens and reread the recent tasks.

Search the server a beat after typing stops. ListTasks is not a cached
reader (a task list must not go stale), so every distinct query is a
round trip; the debounce is what keeps the count down.

Always return a cleanup FUNCTION: React only skips a destroy
that is `undefined`, so an effect that returns None (which is
`null` in the emitted JS) gets called and throws.

The board's placement rule: the task's own step, else the first step of
the kind its legacy status maps to, else the status itself.

A typed query becomes the last row instead, so Enter on a title
still opens the task.

One flat list for the cursor: pages, actions, recent tasks, tasks, Ask.

Until the user moves, the cursor rests on the first row that is not the
page they are already on, and never on Ask: an Enter typed before the
task search answers must not spend a question.

Already there: the page cannot remount, so tell it directly.

An Enter that beat the task search runs once the rows it was for land.

The ⌘/ hint: ask what is typed (or just open Ask). Stopped here so
the layout's own ⌘/ does not toggle Ask behind the palette.
