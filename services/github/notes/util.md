# util

Server-only GitHub App plumbing: app JWTs, installation tokens, HTTP. Every
Python import the feature needs is quarantined HERE (models.jac must stay
Python-free). Nothing returns a credential: `gh_request` hands back an
envelope and `safe_error` keeps only the status and GitHub's own message.

Re-exported so callers get the guard and the request helpers from one
place; the definition itself is Python-free and lives in models.jac.

Installation tokens live ~1h. Cache them in process memory rather than on
the connection node: a short-lived credential written to Mongo is still a
credential at rest, and re-minting after a restart costs one request.
------------------------------------------------------------------- config

--------------------------------------------------------------- app tokens

------------------------------------------------------ installation index

------------------------------------------------------------- deliveries

------------------------------------------------------------ sync lease

------------------------------------------------------------ repo lists

----------------------------------------------------------------- requests

------------------------------------------------------- install completion

------------------------------------------------------------- write-back

## log

The two bases are overridable so the smoke suite can point the app at
tests/smoke/github_stub.py; a deployment never sets them.

## private_key

The PEM is awkward in a .env file, so accept either a base64 blob (one
line, what most secret stores hand you) or the raw PEM with escaped
newlines. Both normalize to a real multi-line key here.

## missing_config

Which half of the setup is missing, so the UI can say so instead of
failing with a bare 500. Empty list means the app is fully configured.

## app_jwt

RS256 JWT signed with the app's private key, the credential that proves
"I am this GitHub App". Max lifetime is 10 minutes; 9 leaves clock slack.

## installation_token

Mint (or reuse) the 1-hour token that acts on one installation.

Trust our own clock over parsing GitHub's expires_at: 55 minutes is
inside the 60-minute lifetime with room for a slow request.

## bind_installation

A GitHub App has one webhook URL for every installation, and a delivery
names its tenant only by installation id. Walkers run on the caller's
root, so this shared table is the one map from an id back to the
workspace that connected it: id = installation id, doc = the root jid.

## release_binding

Drop an installation's row only while it still names `root_jid`, so a
workspace that took the installation over in the meantime keeps it. True
when this call removed the row (its queued deliveries go with it).

## root_for_installation

The root jid bound to an installation, or "" when none is. Never raises:
a store hiccup reads as unknown, and callers treat unknown as ignore.

## due_installations

The bound installations a tick should take next: the one whose pass is
oldest first (an unsynced row sorts by when it was bound), at most `limit`
of them, so one busy workspace cannot starve the rest and every workspace
comes up within ceil(workspaces / limit) ticks. A store hiccup reads as no
workspaces. limit <= 0 reads them all.

## bot_login

The login GitHub stamps on this app's own writes, so a delivery echoing
them can be told apart from a person's change.

## utc_stamp

Verified deliveries wait here until the workspace's own session applies
them: the receiver runs as the system identity, which must never write a
tenant's graph. The row id is GitHub's delivery id, so a redelivery is
refused by the primary key rather than by anything remembered.

## purge_deliveries

Applied rows stay a week as the delivery log, then go.

## touch_installation

The newest verified delivery for an installation, which is what "live"
means on the GitHub tab even while the deliveries wait in the queue.

## lease_owner

One sync pass per workspace at a time, across workers and pods. The
schedule takes the lease for a pass and releases it; a manual sync leaves
it held, so the schedule stays out of a workspace someone is syncing by
hand until the lease expires. False when another owner holds it.

## list_key

The issue and pull request pages the GitHub page renders, kept per repo
in the docs store: the sync writes them and a page load reads them, so no
page waits on GitHub. One row per repo jid, kind and state filter.

## read_repo_list

The stored page, or {} when none is stored (or the store is away).

## drop_repo_lists

A removed repo takes its stored pages with it.

## clock

Monotonic seconds for a walker's time budget; kept here with the other
Python imports so models.jac and the client bundle never see `time`.

## safe_error

GitHub's error bodies can echo request context, so only the status code and
the `message` field ever cross back to the client. Exception text never
does: a requests traceback can carry the full URL and headers.

## gh_request

One GitHub REST call, normalized to {"ok", "status", "data"}. Callers
never see a raw response, an exception, or the token.

A rate-limited response is a 403 with the remaining counter at zero.
Naming it separately keeps "you are throttled" out of "token revoked".

## exchange_code

Trade the install-time OAuth code for a USER token. Used once, to prove the
person completing the install is the person who owns the installation.
Never stored.

## user_owns_installation

Is this installation one the calling GitHub user can actually see?
Installation ids are small integers, so without this a victim's workspace
could be bound to an attacker's installation. {} on any failure = refuse.

## sync_issue_state

Keep the linked issue's state with its card, for repos that opted in:
`closed` closes an open issue (the card reached Done), otherwise a closed
issue reopens (the card left Done). Returns the log-line suffix, or "" when
nothing was written; a failure is logged, never raised.

## repo_policy

A repo's write-back switch ("auto_close" or "label_sync") for one tracked
repo of this workspace; False when the repo is not tracked.

## write_access

[connection, token] when this workspace may write to GitHub now, else [].

## write_failed

A refused write never blocks the move that asked for it: log it for the
operator, and a revoked token marks the connection for the reconnect banner.

## held_label

The name as the task last saw it on GitHub ("" when absent), so a removal
names the label exactly and an add is skipped when it is already there.

## sync_step_labels

The label writes one move makes, for a repo with label_sync: crossing an
arrow adds its GitHub label (on the PR when the arrow carries one and a PR
is linked, else the issue); leaving a step takes off the labels of the
arrows into it that are not kept. `already` is the label GitHub just added to
move the task, which needs no write. Returns the move's log tail, or "".

[label, "pr" | "issue", "add" | "drop"], only what GitHub needs.

A label already gone answers 404; the task's copy follows either way.

## shift_label

The task's copy of a label list with one name added or taken off, so the
next sync reads Flowline's own write as already seen, not as new.

## LABEL_COLORS

GitHub label colours for a step's colour key (the light palette's inks).

## ensure_repo_labels

Create every GitHub label the flow line's arrows name in one repo, coloured
like the step each arrow leads into, so a first write does not make a grey
one. A label the repo already has is left as it is. Returns how many were
made, or -1 when this workspace cannot write to GitHub right now.
