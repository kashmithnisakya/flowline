# GithubSection

The Workspace's GitHub section: the App installation, the repositories it
reads and what each one may do on its own. GitHub sends the install round
trip to /github, which mounts this section at once, so the mount handler
finishes it first and scrubs the params (the nonce is one-shot).

Implementations for the GitHub section. Every walker except GithubStatus
answers one envelope dict, so handlers read `payload["ok"]` and surface
`payload["message"]`: only the server knows why GitHub said no.

## INSTALL_ONCE

GitHub's redirect is finished once per page load. The page used to mount
twice on a full load (a remount is still one route change away) and every
mount runs `boot`, so the in-flight callback lives in module state: the
first mount starts it, every mount awaits it before it reads status
(issue #187). A dict cell, so a function never rebinds a glob.

One "Sync now" press reads at most this many increments; the server
bounds each one by its own page and time budget.

GitHub events arriving inside this window mean live updates are
working; the same window the server uses to shorten its cooldown.

## shortStamp

"2026-08-03T14:20:05" -> "2026-08-03 14:20". Empty in, empty out.

## timeAgo

Relative "3d ago" label from an ISO stamp. Empty in, empty out; anything
older than a month falls back to the plain date. No date libs, just an
explicit if-chain over truncated divisions.

## GithubSection

`syncKey` moves each time the page finishes a read, so a write made in another
section reaches these lists; `onChanged` is the page's reload after a write here.

The repository table is the section's resting view; a repository's
issue and pull request lists take over the panel while this is on.

The committed search: set on an explicit action only (GitHub's
search API allows ~30 requests a minute, so never per keystroke).
The draft is what sits in the input box.

The query the loaded rows answer, live across awaits: a new search
must win over a "more" page that started before it.

When the server last read each list from GitHub (the stored page's
stamp); empty until a list has been read once.

Destination for a repo added without a project; "none" keeps the
import inheriting nothing. A repo WITH a project ignores this.

Repo, tab, state filters and the committed search all address the same
two reads, so one dependent effect covers every change, and only while a
list is open. Search only commits the query here, sidestepping the
stale-snapshot trap.

The address bar mirrors an open list, so a triage view can be bookmarked
or shared and survives a refresh; the resting table leaves it alone.

Something outside the page (the command palette, a header action) asks
for the picker by bumping a counter; `handled` stores (nonce + 1) so a
fresh ref reads as 0 and a remount records it instead of firing.

Initialised before the branch: a name first assigned inside an `if` is
block-scoped in the compiled JS and is gone after it.

The import destination is the repo's own project, chosen when the repo
was added; the import bar shows it instead of asking every time.

The list is the page the server stored; the stamp says how old it is.

## GithubSection.boot

Finish GitHub's install round trip before anything reads status. The
params are consumed once, before the first await: both mounts of the
page read the URL, and the nonce and the OAuth code are single-use.
URLSearchParams is missing from the checker's DOM typings: `any` handle.

Deep links restore the triage view before any data loads: the repo,
the tab, and a committed search all round-trip through the URL.

## GithubSection.finishInstall

One server call per redirect; the page's other mount awaits this same
promise, so both read the connection only after it exists.

## GithubSection.loadShared

One read for the connection, repos, projects and flow line; an issue
list follows only once a list is open (the repoId effect). GithubStatus
stays the read after a disconnect or a sync.

`wantRepo` is a repository the caller has just chosen, to keep selected
over what the last drawn page held.

## GithubSection.adoptLists

One active project is no real choice: preselect it so a fresh
workspace never attaches its first repo to "No project".

The "as" picker offers the org's own flow line steps; imports land on
the start step by default (where new work lands). An org with no
flow line keeps the legacy status list instead.

Land on something readable rather than an empty picker. An explicit
choice already made is left alone, unless its repository has gone.

## GithubSection.followPage

A write in another section (a repo removed in Projects, a project renamed)
reloads the page's lists; this mount keeps its own copy, so it follows.
Only the lists: an older read must not undo a connection this section saw.

## GithubSection.tellPage

After a write here the page's other sections reread what they show.

## GithubSection.startInstall

A full-page hop to github.com; this tab does not come back until
GitHub redirects, so `starting` is deliberately left set.

## GithubSection.runSync

The same bounded loop the board runs, driven by hand: each increment is
capped server-side, so this asks for the next one until it says done.
A history pass resets the cursors on its first round only.

The pass just rewrote the stored pages, so the store is current.

The board is a separate tree; without this it would not show what
the sync just changed until its next poll.

## GithubSection.moreRepos

The query and page are read before the await; a page filtered by
name can come back short or empty and still have more behind it.

Sort the merged list: each page arrives sorted on its own, so
concatenating them would interleave two alphabets.

## GithubSection.attachRepo

Land on the repository that was just added, so the panes show it
when the dialog closes.

## GithubSection.refreshList

The one explicit way to make a page load's list walker call GitHub.

## GithubSection.loadIssues

Read the rows once, here. Reading `issues` back after the walker call
would hand us the render-time snapshot and silently drop this page.

A list never read from GitHub (a repo just added) is read once
here; after that only the schedule and Refresh call GitHub.

## GithubSection.closeList

The address stops naming a list the section no longer shows.

## GithubSection.runSearch

Only commit the query; the dependent effect owns the fetch. Calling a
loader here would read the pre-commit searchQuery snapshot and search
for the previous term.

## GithubSection.importSelected

An explicit pick (repo attached without a project) wins; empty
project_id makes ImportIssues inherit the repo's own project.

The board is a separate tree; without this it would not show the
new cards until its next poll.
