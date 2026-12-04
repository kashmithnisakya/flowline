# projects

Project walkers. Each visits the Projects box or the addressed project
and works there: the traversal from the caller's root is the isolation, so
only a jid-addressed row needs the owned() check.

----------------------------------------------------------------- projects

## read_projects

Declared a pure read so the browser caches ListProjects; the walker body
holds nothing the effect pass cannot classify.

## ListProjects.start

A read never makes the box: no box, no projects.

## ListProjects.gather

Rows live in a local, never a `has` field: a walker's public fields
are serialised into the response beside the report.

## find_project.project_id

Lookup base: resolve the jid once, verify org parentage, then visit.
Resolution is NOT authorization.

## SaveProject.project_id

Empty project_id creates in the box; otherwise updates the addressed
Project.

## SaveProject.create

A new project's tallies and keys are exact at zero, so it is stamped
here and ensure_tallies / ensure_keys never load it.

## ArchiveProject.archive

active=False, tasks and history keep pointing at it.
