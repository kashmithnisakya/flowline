# roster

Roster walkers: members, roles and GitHub repos. Member and role walkers
visit the Members or Roles box (or the addressed row) and work there: the
traversal from the caller's root is the isolation, so only a jid-addressed
row needs the owned() check. Repos hang off the root and stay there.

------------------------------------------------------------------- roster

-------------------------------------------------------------------- roles
Members reach a role through HasRole, so a rename or delete reaches them
by itself; a step's `owner` still holds the NAME and is kept in step here.

## link_roles

Point the member at exactly these roles, by name. A name with no Role node
yet gets one in the box: a free-text role becomes managed the moment
someone holds it.

## read_members

The roster, sorted by name. Declared a pure read so the browser caches the
walker (a `len` or `.sort` in a walker body marks it unknown, uncached).

## ListMembers.start

A read never makes the box: no box, no members.

## ListMembers.gather

Rows in a local, not a `has` field, or the response carries them twice.

## find_member.member_id

Lookup base: resolve the jid once, verify org parentage, then visit.
Resolution is NOT authorization.

## SaveMember.member_id

Empty member_id creates in the box; otherwise updates the addressed
Member. The first name is required, the last optional. `roles` are
names; each becomes a HasRole edge (and a Role node if new).

## SetMemberRoles.roles

Overwrite ONLY the member's roles. The Roles tab toggles one role at
a time; routing that through SaveMember would overwrite email,
github_username and tags with whatever the caller happened to send.

## ArchiveMember.archive

active=False, never delete, history edges must survive. Open
(non-Done) tasks lose their AssignedTo edge so live work returns to
Unassigned; Done-task edges stay for history.

Filter to Task explicitly: the reverse read also surfaces the
box's generic parent edge, which has no `status`. The status
predicate is pushed, so the Done history is never loaded.

## SaveRole.name

Create or update the role named `name` (get-or-create). `new_name`
renames; members follow through their edge, step owners are rewritten;
renaming onto an existing role is refused. Blurb overwrite is opt-in via
touch_blurb so assignment can't blank it.

## DeleteRole.name

Deletes by name: the Role node (its HasRole edges go with it), its AI
responsibilities, and any flow line step owner naming it.

## DeleteRole.start

No box means no Role node; a free-text step owner can still name it.

## AddRepo.full_name

Creates (or reuses) the repo node under root and points the given
project at it. A project is required: the sync files every issue it
finds under the repo's project, and a task always has one. Re-adding
with another project moves the repo there.

## AddRepo.add

The client normalizes pasted URLs, but the walker is the endpoint
anyone can call, and this name later lands in an api.github.com
path. Reject anything that is not plainly "org/repo".
