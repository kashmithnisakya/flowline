# AssistantDock

Ask: the assistant panel, mounted once in the root layout so the transcript
survives closing it. `docked` (1280px and up) is a right column that pushes the
page, otherwise a sheet. One composer takes both questions and changes; a change
comes back dashed. A turn is a plain dict (`role`, `kind`): an obj would create a
models <-> walkers import cycle.

Implementations for the assistant dock. Every LLM call is one `root spawn`
of a bare walker (JWT + per-root isolation). The model never mutates: only
`applyProposal` writes, after the user presses Apply, via CreateTask/MoveTask.

## QUICK_ASKS

Titles shorter than this are too likely to match an ordinary word.

## isoDaysAgo

An ISO day `back` days before today, in the browser's own timezone.
toISOString() is UTC, so shift by the offset first, or a late-evening user in
UTC+5:30 asks for tomorrow's standup.

## announceRefresh

Tell the rest of the app that the graph changed. The board listens for this
so an applied proposal shows up at once instead of on its next poll.
dispatchEvent and CustomEvent are absent from the checker's DOM typings.

## noteSection

One section of the plain-text form of a standup note, for the clipboard.
Empty in, empty out, so a quiet day copies as a short note.

## citeOrder

Sort key for citations: where the title first appears in the answer.

## citeLength

Longest title first, so a short title cannot claim part of a longer one.

## isWordChar

A letter (anything with case) or a digit, for the word-boundary test.

## findTitle

Where `needle` first appears in `hay` as whole words, outside every span a
longer title already claimed, or -1.

## AssistantDock

Pin the transcript to the newest turn. Without this a long standup note
or a proposal lands below the fold and its Apply button is unreachable
until the user scrolls, which reads as a dead button.

Docked, opening focuses the composer and Escape closes only from inside
the column, so an Escape meant for a dialog, menu or the palette leaves it
open. The sheet (below 1280px) is a Radix dialog that does both itself.

The palette's "Ask" action hands its typed question over as an event. The
composer takes focus even when the panel was already open.

A quick ask disables the button that ran it, so focus moves on to the
composer. Not on a phone, where that would raise the keyboard.

Back to the top bar's Ask button, unless another dialog now holds focus.

The index travels with the row so the JSX never needs tuple unpacking.

The sheet names itself through Radix's title; the column through an id.

## Citations

The tasks an answer names, as links that open the card on the board.

## NoteList

One labelled group inside a standup note. Renders nothing when the list is
empty, so a quiet day produces a short note rather than four bare headings.

## ProposalCard

A proposed board change awaiting confirmation. The model produced it; nothing
reaches the graph until Apply calls the ordinary CreateTask / MoveTask walker.

## AssistantDock.quick

The one entry point for every LLM call: the composer and the quick chips land
here. `kind` picks the walker; "message" lets the server tell question from change.

A week of context, so "what did Nadia do last week" has something to read.
The note chips narrow it to the period they name.

Declared before the branch: a name first assigned inside an `if` is
block-scoped in the compiled JS and is not defined after it.

`history` carries the conversation across the await. Reading `turns` again
after the walker call would see the value captured when this handler was
created, so the second append would silently drop the question.

One user-facing line for every way the model can fail to answer. The
walkers log the real cause server-side; nothing about keys or billing
belongs in a browser.

## AssistantDock.citeTasks

The working tasks whose titles the text names as whole words, in the order it
names them. The walkers return prose, not ids, so a title match is the
citation; ListTaskTitles carries ids and titles alone.

## AssistantDock.applyProposal

`turns` is list[dict], so the payload arrives untyped; the walker already
validated status and priority against the real vocabularies.

The model returns a title, never a jid. The server ranks an
exact title first, then a prefix, then a containment match, so
the first row is the card "the onboarding flow" meant.

A task always has a project: the one the model named, else
the first active one, and the toast says where it went.

The walker creates nothing (and reports nothing) for a project
it refuses, so an empty report is a failure, not an apply.

The board is not in this component tree, so tell it to refetch
instead of leaving the change invisible until its next poll.

## AssistantDock.toggleMic

Interim results stream in, so the composer fills as the user speaks.
