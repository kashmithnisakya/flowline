# schedule

The scheduled GitHub sync. Every SYNC_INTERVAL_SECONDS one worker (the
runtime's own sched: lease picks it across workers and pods) walks the
gh_installations index and runs one SyncGithub(auto=True) pass in each bound
workspace's own root, so no page load waits on GitHub. A per-workspace lease
keeps two passes apart and yields to a manual sync. A tick takes at most
FLOWLINE_SYNC_MAX_WORKSPACES of them, oldest pass first, so a long pass
delays the rest by a tick instead of blocking them.

## interval_seconds

Read once at load. The gates shorten it to observe a pass; a deployment
keeps the default. Never under ten seconds.

## max_workspaces

How many workspaces one tick takes. The rest come up on the next ticks,
oldest pass first. Zero or less means every bound workspace, one tick.

## drop_dead_binding

A binding outlives its workspace only when the root is gone or no longer
holds that installation (the connect race #187 fixed, a store reset). The
tick drops such a row instead of visiting it forever; an invalid
connection keeps its row, so an unsuspend delivery can still reach it.

## sync_workspace

One pass in the workspace's own root: inside the walker `here` and `root`
are that root, so owned() and every helper work unchanged. Reports come
back on the walker; a failure is logged and the tick moves on.

A pass on cooldown reports the previous stamp back; a pass that
ran stamps a new one, even with nothing to poll.

## sync_connected_workspaces

A workspace bound inside the last interval is still being set up
on the GitHub page; its first pass is the next tick.

The holder's own pass covers it, so stamp and move on rather
than offering it again at the head of the next tick.

Stamped even when the pass failed: a workspace that fails every
time must not hold the head of the queue.

## sync_connected_workspaces

neojac fixes a scheduled function's interval as the program compiles, and
Flowline's is a deployment's to choose (FLOWLINE_SYNC_INTERVAL_SECONDS). So
the function is due every ten seconds, the least the knob allows, and does
nothing until the chosen interval has passed since its last pass.

## sync_workspace

A scheduled function runs for no caller, so `root` is no one's there: the
workspace's root is looked up by its id and the pass is spawned on it.

## syncing

A scheduled function runs on the thread that listens, and a pass waits on
GitHub, so the tick only starts the pass, on a thread of its own, and no
request waits for it. A tick that finds the last pass still running starts
none.
