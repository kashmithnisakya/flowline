# github

GitHub walkers: connect an installation, read issues and PRs, import issues
as tasks, open an issue from a task. Auth is an App installation (tokens minted
per call, never reported). Every walker but GithubStatus reports ONE envelope,
{"ok": True, ...} or {"ok": False, "error", "message"}. The poll runs on the
server schedule (services/github/schedule.jac) and by hand; no walker a page
load calls reaches GitHub.

Ceilings, because walker endpoints have no built-in pagination or rate
limiting: a hostile client should only ever burn its own installation's
GitHub quota.
--------------------------------------------------------------- connection

---------------------------------------------------------------- reads

---------------------------------------------------------------- writes

------------------------------------------------------------------- sync

------------------------------------------------------------- deliveries

## INSTALL_WINDOW_MINUTES

An install round trip that has sat unfinished for this long is a stale tab,
not a person mid-flow.

One sync call reads at most this many 100-item pages across every
repo, and issues no new request once this many seconds have passed;
the repo cursors carry the rest to the next call (has_more).

The scheduled pass (auto=True) skips a workspace synced this recently;
shorter than the schedule's interval, so a quiet workspace is polled
on every tick.

While deliveries are flowing the poll is only a catch-up, so the auto
pass waits this long instead (every third tick); a workspace goes back
to the short cooldown once the newest delivery is older than the window.

A stored issue or pull request page older than this reads as stale on
the GitHub page (it offers a refresh); a healthy schedule rewrites the
pages at least every LIVE_SYNC_COOLDOWN_MINUTES.

The per-workspace sync lease: the schedule holds it for one pass and a
manual sync leaves it held, so the schedule stays out of a workspace
someone is syncing by hand. Shorter than the schedule's interval.

The review states that answer a review request. A commented review is
not a verdict and leaves a pending request pending.

Sub-issue child lists fetched per sync, stalest families first by
walk order. Counts are free (they ride the issue list); only the
child links cost a call, and only when a family changed.

Queued webhook deliveries applied per drain; a longer backlog drains
over successive calls.

GitHub's closing keywords: "Closes #12" or "fixes org/repo#12" in a
PR body links the PR to the task tracking that issue.

## ensure_bound

A connected workspace whose installation has no index row claims it on
its next status call: workspaces connected before the index existed, and
the one left behind after another workspace took the installation over
and disconnected. One keyed read per call; a memo would go stale across
worker processes.

An invalid connection stays out of the index: a deleted installation
must not be re-bound by the next status call, and a reconnect binds
the new id itself.

## token_of

The token for this workspace's installation, or "" when the workspace is
not connected. A 401 anywhere flips the connection to "invalid" so every
GitHub surface can show one reconnect banner.

## read_connection

Declared a pure read so the browser caches GithubStatus. ensure_bound's
one index write (a claim of this workspace's own installation) is
idempotent and nothing a cached reader shows, so it counts as none.

## GithubStatus.reports

Cheap, no GitHub call: every page showing GitHub UI opens with it.

## StartGithubInstall.reports

Hands back the install URL carrying a one-shot nonce, stored server-side
and burned on use so a forged callback cannot bind another installation.

## CompleteGithubInstall.code

Finish the round trip GitHub redirected back from. Two checks before
anything is stored: the nonce matches the one this workspace issued (CSRF),
and the GitHub user can actually see the claimed installation, since
installation ids are small integers a forged link could otherwise pick.

## CompleteGithubInstall.finish

One shot: burn the nonce before doing any work with it, so a
replayed callback cannot take a second run at the checks.

## DisconnectGithub.reports

Forgets the installation. Imported tasks and their links stay: they
are this workspace's own data, not GitHub's.

## DisconnectGithub.disconnect

Not `drop`: jac 0.36.1's instrument_drops pass reserves `inst` and an
ability named drop collides with it, 422ing the endpoint (issue #123).

## ListGithubRepos.query

One GitHub page (100) of the repos this installation was granted,
filtered by `query` after the fetch, so a page under a query can run
short. `attached` marks the ones already tracked in the workspace;
`has_more` says whether GitHub holds another page.

## owned_full_name

Shared guard for the repo-addressed reads: resolve, type-check, verify the
repo hangs off THIS root, then verify the name is safe to interpolate into
an api.github.com path. Returns "" when any step fails.

## assignee_logins

An issue's label names, from the API's list of label objects. Shared by
the browse rows and the import so both read labels the same way.

## linked_issues

The task jid per issue number for one page of GitHub items: one pushed
lookup for the page, never a walk over the workspace.

## linked_pulls

The same for pull requests, by number or by a hand-pasted link.

## pr_number_from

People pasted PR links by hand long before any of this existed. Reading a
number out of one lets those tasks join the sync without being re-entered,
but only for repos the workspace actually tracks.

## repo_from_api_url

Sub-issue payloads name their repo as an API url; a child can live in a
different repo than its parent, so the repo is read per child.

## pr_state_of

GitHub reports a merged PR as state "closed" with a merged_at timestamp,
and a draft as state "open" with draft=true. The board wants those apart.
A PR read off the issues stream carries merged_at under `pull_request`.

## fetch_repo_page

One page of a repo's issues or pull requests from GitHub, the way the
list walkers and the sync's list refresh both fetch it.

## trim_issue

What a stored item keeps, in GitHub's own shape so a row is built from a
stored item and a live one alike. Bodies never go in the store.

## issue_rows

The rows for one page of GitHub's issues list. Pull requests ride that
list too (they carry `pull_request`) and belong on the pull request tab.

## keep_repo_list

Keep one fetched page as the repo's stored page for that kind and state.
GitHub answers at most PAGE_SIZE items; the slice holds a stand-in that
answers more to the same size.

## stored_page

A list walker's page 1 from the store: no GitHub call. `synced_at` is
empty when nothing is stored yet, and `stale` says the page is past the
cache window (or missing), so the GitHub page can offer a refresh.

## live_page

A list walker's page from GitHub, on an explicit refresh or for a later
page; page 1 replaces the stored one.

## ListRepoIssues.repo_id

One page of a repo's issues. Page 1 comes from the page the sync
stored (`synced_at`, `stale`) and never calls GitHub; `refresh` or a
later page reads GitHub, and page 1 then replaces the stored one.

A foreign repo jid reports an empty page rather than an error: it leaks
nothing about whether the id exists, and burns no GitHub quota.

## ListRepoPulls.repo_id

One page of a repo's pull requests, served the way ListRepoIssues is:
page 1 from the store unless `refresh`, later pages from GitHub.

## SearchRepoItems.repo_id

One page of GitHub search results scoped to one repo. `kind` picks issues
or PRs; rows use the list walkers' shapes. GitHub allows ~30 searches a
minute, so the client only calls on an explicit action. Foreign repo: empty.

## SearchRepoItems.search

Search items nest merge status under pull_request rather
than at the top level, so pr_state_of needs a flattened view.

## first_done_step

The done step closed issues land on: first done-kind step by sort order,
or "" for an org with no flow line yet (plain "Done" then applies).

## auto_done_land

One opted-in automation move: append the card to the done column and log
why. `peak` below zero means the column is not yet scanned; the caller
keeps the returned peak so a sync scans the done column at most once.

## entry_landing

Where auto-filed issues land: the first start-kind step of the flow line
as [status, step_id], or ["Backlog", ""] for an org with no flow line.

## file_issue_item

Create ONE task from a GitHub issue payload; shared by manual import and
the auto-sync pass. `peaks` caches the top sort_order per landing status,
one scan per column instead of one per row. The caller has already ruled
out PRs and existing (gh_repo, gh_issue_number) tasks.

GitHub's own dates: a closed issue then lands in the week it was closed
and ages out of the board's recent-done window like any other task.

Map GitHub assignees onto roster members by username. Anyone without
a match is simply left off; we never invent people.

## ImportIssues.repo_id

Turn chosen issues into tasks, once each: (gh_repo, gh_issue_number) is
the identity. Closed issues land on the done step, the rest on the chosen
step; `step_id` wins over `status`, which only applies with no flow line.

## ImportIssues.pull

Step wins over status: tasks store step_id AND the mapped legacy
status, so everything keyed on what a status MEANS keeps working.

Closed issues always land on the done step (first by sort order),
or plain "Done" for an org that has no flow line yet.

An explicit project wins; otherwise inherit the repo's own project,
which is structurally owned already (root -> Project -> HasRepo).
A list, not an Optional: the checker does not narrow through `if`.

## CreateIssueFromTask.repo_id

Open a GitHub issue for this task. The one and only write to GitHub,
and one-way: later task edits never touch the issue.

## CreateIssueFromTask.push

In a Task entry ability `here` is the task; `root` is the caller's
own root, what ownership is measured against.

## SetRepoAutoSync.repo_id

Turn auto-filing of new issues on or off for one repo. Enabling
clears the cursor so the next sync backfills the repo's history; the
(gh_repo, gh_issue_number) identity keeps re-runs duplicate-free.

## SetRepoAutoDone.repo_id

Per-repo policy: a merged PR or a closed issue moves the linked card
to the done step on the next sync. Off, the board only shows nudges.

## SetRepoLabelSync.repo_id

Per-repo policy, off by default: a move across an arrow with a GitHub
label writes that label to the issue or its PR, and leaving a step takes
off the labels not kept. Turning it on creates the flow line's labels in
the repo, coloured like their steps; `labels` says how many were new.

## SetRepoAutoClose.repo_id

Per-repo policy, the reverse of auto_done and off by default: a card
landing on Done closes its GitHub issue and one leaving Done reopens it.
The receiver drops the App's own echo, so neither is applied twice.

## SyncContext

Everything one sync increment needs, built once per call. The task
lookups are caches filled per page of items (prefetch_*) or per key
(issue_task / pull_task), each one pushed query, so an increment reads
the tasks it touches and never the workspace. Request-scoped, never
persisted; the counters are what sync_summary reports.

## SyncContext.looked_key

Keys already looked up, hit or miss, so a miss is not asked twice.

## SyncContext.step_peaks

Each step's column top, for tasks the flow line's triggers move.

## SyncContext.linked

Linked tasks this increment looked at (a lookup that hit).

## SyncContext.unfiled

New issues on an auto-sync repo that has no project: nowhere to
file them, so they are counted and left for the next pass.

## SyncContext.filed

Tasks this pass filed; log_imports writes them at its end.

## sync_context

One walk over the repos builds the context. Hand-pasted PR links not yet
numbered are adopted here so they join this increment, but only when
they point at a repo the workspace tracks. An adopted task goes straight
into the lookup cache: a write is not visible to a pushed query until
the next request, so the store would still answer with the old number.

## prefetch_issues

Fill the issue lookup for the numbers on one page of items, one query.

## issue_task

The task linked to one issue or PR, as a list (empty when none). A key
not prefetched costs one query the first time it is asked for.

## remember_issue

A task the increment filed joins the lookup, so a later item for the
same issue on the same page finds it.

## reseed

GitHub's dates can move a Done task between "moved to Done" and "created
already Done", and move the weeks it counts in; the project's seeded tally
and weekly history follow. `before` is history_days ahead of the change.

## stamp_updated

GitHub's own updated_at for the newest item applied to a task, kept
monotonic so an older event can never roll a newer one back.

## closed_refs

The issue numbers a PR body closes in `full_name`, in the order written.

## pr_task

The task a PR belongs to, as a list (empty when none). A PR nobody linked
yet joins the first task whose issue its body closes, unless that task
already carries a PR: the one a person pasted wins.

## added_labels

Labels newly on `now` against what the task held; the held list moves on.

## apply_pr_item

One PR off the stream: link it to its issue's task, refresh the PR state,
and let the flow line act on a new label or a merge. A merge nothing on
the flow line waits for lands on the done step for an opted-in repo.

Otherwise merged means done, but only for opted-in repos and only
from statuses where the chip would suggest it.

## apply_issue_item

One issue off the stream. A new issue files on an auto-sync repo; a linked
task refreshes its state, lands on the done step when a closed issue meets
an opted-in repo, and takes the family counts. True when the sub-issue
list may have changed and is worth a refetch.

GitHub's dates win when they are earlier: a sync-stamped import is
corrected, while a card that closed its own issue keeps its moment.

A closed issue is terminal on GitHub's side, so an opted-in repo
moves the card from any open status.

GitHub's assignees ride every issue item, so assigned and unassigned
need no action of their own. The card's own assignees are the
roster's: the workspace sets those, and a sync never rewrites them.

A label newly on the issue can move the task along the flow line.

Sub-issue family: counts ride the stream. A family that shrank to
nothing releases its children here; one that moved asks for the child
list, and the caller decides whether the budget allows the fetch.

A family whose children were never stamped asks for the child list;
one bounded read per parent, remembered for the increment.

## refresh_family

Refetch one parent's sub-issue list and stamp each child we hold. The only
GitHub call the stream apply makes; the caller caps it by SUB_ISSUE_CAP
and the time budget.

## delivery_outcome

Everything below applies the webhook deliveries the receiver queued, in the
workspace's own session and through the helpers the poll uses; nothing
here calls GitHub.

## event_time

When GitHub says the change happened, so the log files it under that day
rather than under the delivery's arrival.

## stale

Deliveries arrive out of order; an item no newer than the last one applied
to the task would roll state back.

## apply_pull

Who is waiting on whom rides the PR event: the request is a fact about
the PR, and its answer arrives later as a review of its own.

## rereview

New commits on a linked PR while its task sits on a step with AI
responsibilities: queue them again. The runner reviews the newest commit and
skips one it already reviewed, so a commit is reviewed once.

## apply_review

A review submitted on the linked PR. Only a verdict is recorded: a
commented review answers nothing, and letting it overwrite a pending
"changes_requested" would say the branch is clear when it is not.

## apply_family

Family edges arrive as their own event, so the counts and the parent link
come straight from the payload instead of the poll's child-list refetch.

## apply_installation

The App's own lifecycle: none of it touches tasks. A deleted installation
leaves the connection in place, invalid, so the GitHub tab shows the
reconnect banner; the index row goes so the receiver drops what follows.

## apply_repo_access

A repo taken out of the installation keeps its tasks and links (the same
promise DisconnectGithub makes) but stops auto-filing and auto-moving.

## drain_deliveries

Apply what the receiver queued for this workspace, oldest first. The index
names one workspace per installation, and only that one drains, so two
accounts holding the same installation cannot race for the queue. One
context serves the batch; each delivery sets the stamp to its own event
time; a delivery that raises is marked failed so it cannot block the rest.

## refresh_repo_lists

Refresh the open issue and pull request pages the GitHub page reads for
one tracked repo, in place of what an earlier pass stored.

## SyncGithub.auto

One bounded increment of the GitHub sync. Every tracked repo's issues
stream (issues AND pull requests, oldest update first) is read from the
repo's cursor and each item goes through apply_issue_item or
apply_pr_item; the call stops at the page or time budget with `has_more`.
The schedule runs it with `auto`; the Sync buttons run it by hand.

## SyncGithub.page_budget

Pages this call may read, clamped to SYNC_PAGE_BUDGET; 0 means
the cap.

## SyncGithub.full

Re-walk every tracked repo from its first issue: the update path
then corrects what an earlier import stamped. One call resets the
cursors; the rounds that follow continue from where it stopped.

## SyncGithub.refresh

A hand-driven sync holds the workspace's lease so the schedule
stays out of its way; a lease held by a pass in flight is no
reason to refuse the person.

Queued deliveries first: they need no token, no budget and no
cooldown.

The token is minted only once a poll will run: a pass on cooldown
makes no GitHub call at all.

An empty cursor means "from the beginning": right for an
auto-sync backfill, wrong for a repo that only holds imported
tasks. Those start from the earliest sync stamp among their
tasks, since everything older was fresh when it was imported.

The page's linked tasks in two queries, before any item
asks for one of its own.

The cursor moves only once a page is fully applied, so a
budget stop between pages resumes cleanly. A page that did
not move it (100 items updated the same second) pages on
instead, or `since` would return the same page forever.

The GitHub page's open lists ride on a pass that reached the end
of every stream with time left: two GET calls per tracked repo.

## sync_summary

The one report shape every sync path returns, so the client reads the
same keys after an increment, a cooldown skip, or a GitHub failure.
`counts` is [linked, refreshed, auto_added, auto_done, scanned, pages,
lists] (repos whose stored issue and pull request pages were rewritten).
