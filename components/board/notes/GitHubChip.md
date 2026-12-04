# GitHubChip

GitHub facts for a board card as text: the linked number, and the nudge a
merged PR earns. Auto-done repos move the card server-side on sync instead,
from the same statuses (MERGE_SUGGEST_STATUSES).

## linkNumber

The trailing number of a GitHub issue or pull URL, 0 for anything else.

## ghNumber

The number a card shows: the synced issue, else its PR, else a pasted link.
