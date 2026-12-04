# agents

Agent setup on the client: a blank draft, what a responsibility template fills
in, the status a row shows and the node graph an agent starts on its canvas.
Pure data, no walker calls and nothing from the browser.

## draftOf

A saved agent as an editable draft.

## covers

Does this access cover tools of this kind?

## agentOf

Does a role already have an agent?

## dutiesFor

The responsibilities a role usually takes, by its name. A role this does not
know starts with none.

## stepOfKind

The earliest step of a kind on this flow line, or "".

## applyDuties

The draft after its responsibilities changed: their tools and prompts are
gathered, the access they need is switched on, and an empty trigger takes the
first one's usual step or event.

## withAccess

The draft with one access kind switched, and any tool it no longer covers dropped.

## seedFor

A starting agent for a role, from the responsibilities that role usually takes.

## whenText

When an agent wakes, in words.

## statusOf

[label, tone] for a row: what an agent needs, or whether it is on.

## startCanvas

The graph an agent starts on its canvas: when, what it reads, the prompt,
an approval when it only suggests, then what it does.
