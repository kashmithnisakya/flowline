# filters

Saved filters: the board's filters kept on the account, so the board opens
on them in any browser, and named filter sets for the board and the tasks
table. The sets ride on GetWorkspace and the board's filters on
BoardSnapshot; these walkers only write.

## FILTER_SET_MAX

Keys whose value is one of a few words, on any page: any other value
drops the key.

## clean_filters

`raw` as it is stored: the page's keys only, each a trimmed string that is
not the key's default, and a listed value for the keys FILTER_CHOICES names.

## name_taken

Is `name` already taken on the page, ignoring case and the set `except_id`?

## SetBoardFilters.filters

Keep the board's filters on the account. `filters` is stored as
clean_filters leaves it; `set_id` names the saved set they came from and
is kept only when it is one of this account's board sets.

## SaveFilterSet.set_id

Name a set of filters. No `set_id` creates one on `page`; otherwise the
addressed set takes the name and the filters (a rename sends its own
filters back). A name is 1 to 60 characters and unique on its page
ignoring case, a set filters on something, and a page holds at most
FILTER_SET_MAX sets; anything else reports {"ok": False, ...}.

## DeleteFilterSet.set_id

Delete one saved set. The board keeps its filters, and forgets the set
as the one they came from.
