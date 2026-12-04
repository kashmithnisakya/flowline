# board

The Board's API: one walker for everything the page renders. NEVER nest
`root spawn` here -- a nested walker's reports come back EMPTY (see
services/insights/insights.jac). Everything traverses the caller's root directly.

## BoardData.rows

One page of one project's working set, plus the workspace lists the
board renders. `project_id` is the project the page was scoped to (the
default when the request named none). The workspace fields are filled
only when `with_workspace` asks: the poll has no reason to refetch them.

## BoardData.flow_name

The rest of WorkspaceView, so the board can prime the client's
workspace cache from its own result.

## BoardData.board_filters

The board's filters as the account left them (FilterSets.board),
the saved set they came from, and whether they were ever saved.

## BoardSnapshot.page

One project's board in one call. `project_id` picks the project; an
empty, foreign, archived or unknown id falls back to the caller's own
default project (the earliest created), and the report says which was
used. `with_workspace` adds the roster, flow line, GitHub state and saved
filters the boot needs; the poll leaves it off and pays for the working
set alone. Only that set is loaded: `older` is the project's Done tally
less the Done rows the cutoff kept, and `categories` is the workspace
list the projects' box keeps on write.

## BoardSnapshot.gather

Sorts are stable, so the jid pass underneath the real key is what
keeps a row from swapping pages between two requests.

One definition of the lists and their order, shared with
GetWorkspace, which the other pages read on their own.

A read never makes the box; writers take the first one.
