# MemberDialog

Create/edit dialog for a roster member: multiple roles, tags and project
assignments as chips; the page owns all state. Roles follow the workspace: a
non-empty `roleOptions` renders toggle chips (held roles outside the options
stay removable), empty falls back to type-and-enter free text.

## Chip

A toggle chip, sentence case and square like every other control: picked
shows a tick in foreground weight; a removable one ends in a cross.

## MemberDialog

Filter BEFORE the loop: a wrapper span around a conditional chip stays
in the flex row as an empty item and doubles the gap.

Held roles the flow line does not define (free-text from before a
template was applied). Shown as removable chips beside the options.
