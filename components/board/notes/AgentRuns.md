# AgentRuns

AI reviews: one task's newest run in the sheet, with the earlier ones a click
away. Polls while a run is queued or running, and calls `onSettled` when the last
open run settles, so the page can refresh the row's chip. Nothing with no runs.
The first read counts as a settle: the row may predate a run that has since ended.

## AgentRuns

Either way the run moved off or onto the queue: settle the chip later.
