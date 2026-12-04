# sharedindex

What Flowline keeps for no one workspace, under `root.shared`: which
workspace a GitHub App installation is bound to, the webhook deliveries
waiting for their workspace, the cached lists of a repository's issues and
pull requests, the workspaces with AI runs queued, and the leases that keep
two instances off one workspace's background pass.

On jaclang these were rows of the runtime's `jac_docs` table, written by SQL
of the app's own. neojac's store answers rows by their ids and has no query
language, so each is a node in a box under the shared root, found by walking
the box. Untyped documents (a delivery's payload, a list's items) are kept as
JSON text.

A write here is kept with the rest of the call's graph, when the call
returns: unlike the SQL it replaces it is not kept at once, and a call that
raises keeps none of it. A lease is the exception: `acquire_lease` and
`release_lease` commit, so another instance sees the lease before the work
it guards starts.

## workspace_root

A workspace's root by its id, for work that runs for no caller (a scheduled
function, a webhook): `root` is no one's there.

## keep_now

Commit, and say whether it was kept. Another instance's write getting ahead
is `False`, not an error: the caller did not get what it asked for.

## due_installations

The bound installations, the one synced longest ago first.

## acquire_lease

Take `key` for `ttl_seconds`, unless another owner holds it and it has not
lapsed. The same owner taking it again extends it.
