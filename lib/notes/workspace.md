# workspace

The workspace read every page fires together with its own data, cached
for a minute in module state. The runtime's own reader cache is flushed by
any walker it cannot classify (every task list, by design), and a page fires
one in the same batch, so this cell is what actually serves a second mount;
BoardSnapshot primes it from the board's own result and every roster writer
calls forgetWorkspace() after its write.

## emptyWorkspace

The last view, when it landed (ms) and the read in flight, so two mounts
in the same tick make one request. A dict cell, not a `has`: every page
reads the same one, and a full page load starts it empty.
The shape a failed read comes back as: every list empty, nothing connected.

## shapeOf

A WorkspaceView (or a BoardData, which carries the same fields) as the
dict pages consume.

## rememberWorkspace

Keep this view as the workspace for the next minute. The board calls it
with its snapshot, so the pages after it mount without a request. The
sidebar hears `flowline:workspace` and redraws its projects from the cache.

## cachedProjects

The cached view's projects, whatever its age: the sidebar lists them and
never reads the workspace itself. Empty before any page has read it.

## cachedAiOpen

How many AI runs were open when the workspace was last read, for the sidebar.

## forgetWorkspace

Drop the cached view: every roster writer calls this right after its
write, before any refetch, and a session change does too.

## loadWorkspace

The workspace view: the cached one while it is younger than TTL_MS,
otherwise one GetWorkspace shared by every caller until it lands. A
failed read is the empty shape and leaves nothing cached.
