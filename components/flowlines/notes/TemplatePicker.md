# TemplatePicker

First-run gallery: pick how the team moves work. Every card reads its steps,
roles and send-backs from FLOW_LINE_TEMPLATES itself, so what a team sees is
what ApplyTemplate seeds. The "simple" template is the recommended one.

## PLAIN

Plain-language summaries by template key; a template without one falls back
to its own description.

## templateRows

Template rows ready for JSX: steps as name and colour, the roles, and each
send-back spelled out. Typed locals, the checker cannot subscript the
template's nested `any` values inside the tree.

The recommended template leads the list wherever it sits in constants.
