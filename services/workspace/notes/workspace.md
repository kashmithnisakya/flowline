# workspace

The workspace read: the roster, projects, flow line, repos, roles,
saved filter sets and GitHub connection every page renders
beside its own rows, in one call. BoardSnapshot fills its workspace fields
from the same helper, so the board and the other pages never disagree on a
sort.

## WorkspaceView.members

The workspace part of BoardData plus the flow line's own record
(GetFlowLineMeta) and the full connection view (GithubStatus), so a page
needs no second call for either.

## WorkspaceView.filter_sets

Every page's saved filter sets, by name.

## WorkspaceView.webhook_live

A delivery reached the receiver inside the server's live window,
so the board polls its queue every 20 s; otherwise once per poll.

## WorkspaceView.ai_open

AI runs queued or running, which the sidebar's AI link shows.

## workspace_view

The one definition of the workspace lists and their order. `ensure_bound`
rides along as it does on GithubStatus: a connected workspace with no index
row claims its installation on its next read.

A read never makes the box: no box, the defaults.

## read_workspace

The declared read GetWorkspace reports through, so the browser caches it;
a write anywhere invalidates it. Its own helper on purpose: the effect
pass did not see the decorator on workspace_view, which board.jac also
imports, and the API gate pins this walker as cacheable per build.

The projects ride with their tallies (the Projects tab's open counts),
so a project from before the tallies existed is filled here, once.

## GetWorkspace.reports

Everything a page needs beside its own data, in one read: the lists
BoardSnapshot carries with `with_workspace`, the flow line's name and
template key, and the GitHub connection view. No GitHub call.

## Organization

The workspace's own name. An account is the organization, and the accounts
plugin keeps no profile, so the name is a node on the caller's root.

## SaveOrganization.keep

The first save makes the node; a name is cut at ORG_NAME_MAX characters.

