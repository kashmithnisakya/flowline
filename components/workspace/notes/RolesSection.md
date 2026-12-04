# RolesSection

Roles: the link between people and the flow line. Each row says who holds
the role (assigned right here), which steps name it as their owner and what AI
it has (the AI page edits that), and renames or deletes it from its own menu.
The lists are the page's; a write here refetches through the page's own loader.

Implementations for the Roles section.

## RolesSection

The add row is open while this is set, with its own drafts.

Name of the role being renamed in place, with the drafts the inputs
bind to. Empty means nothing is being edited.

Managed roles first, in their stored order, then any free-text role
still held by someone. One list drives the rows.

## RolesSection.refresh

After a write here: drop the cached view and let the page reload its
lists, so the section and the page never disagree.

## RolesSection.addRole

SaveRole is get-or-create by name, so adding a duplicate is a
harmless no-op rather than a second row. touch_blurb only when
something was typed, or re-adding a name would blank its wording.

## RolesSection.setHolders

Only the people whose membership of this role changed are written, and
each one keeps every other role they hold.
