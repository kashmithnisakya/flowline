# kinds

Step-kind and colour metadata shared by every flow line surface. The step
stores a colour KEY; class strings stay literal here or Tailwind drops them.
A step colour shows only as a swatch or a 2px rule; kind is a glyph, never a tint.
A module of the site: what other modules take from it is `:pub`.

The step's colour as a 2px rule (a board lane header, a roadmap row).

Drag-over highlight: an outline in the column's colour, no tinted fill.

## KIND_LABEL

The glyph's ink. Only blocked earns andon red; the rest stay quiet so
the step colour next to the name is the one colour on a node.

Every table keys the same six tokens (--step-X, -ink, -wash in
styles/global.css), so light and dark are the token's business.

Kept for callers from before the redesign: a card is a plain surface
now, whatever its step colour.

## DOT_VAR

The same colour as a raw CSS value, for inline styles.

## CARD_BAR

No coloured left bars any more; the key set stays so old lookups resolve.

## colorKey

One neutral count badge; the step colour no longer tints counts.

## CARRY_LABEL

What a transition carries: an issue (no code yet) or a PR (code, waiting on
a person). Shown as a quiet word before the label, never as a tinted chip.

The triggers a transition can carry (constants.TRANSITION_TRIGGERS),
as the edge editor offers them.

## triggerNote

What moves a task across on its own, in words; "" for a hand-only arrow.

## ownerWord

A step's owner as a card or sheet says it.

## ruleWords

What a step asks of a task to enter it, in words; "" for no rules.

## nodeCount

A card's count line. A done step counts recent Done, the seven days the line
is read over (GetFlowLine's done_days), not open work.

## moveRefusal

The client copy of WorkflowStep.refusal for a task moving from `fromStep`
to `stepId`: why the server would turn the move away, "" when it would not.
Staying on the same step is no move, so no rule applies.
