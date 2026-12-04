# constants

flowline - shared vocabulary lists.

## STATUSES

Open work that someone has actually picked up, as opposed to Backlog
(not started) or Blocked (stopped). The Overview reads it as "active".

Statuses where "the PR merged" means the work is done: the board chip
suggests Done here, and auto-done repos move the card here on sync.

What a step MEANS independent of its name; the app keys behaviour on
the kind, so renaming a step is always safe.

Default colour key per kind; the client maps keys to literal classes.

What a transition carries: an issue (no code yet) or a PR (code,
waiting on a person). Empty is fine and means untagged.

What moves a task along a transition on its own, from the step the
arrow leaves: a GitHub label added to the issue or its PR (the
transition's `match` names it), the PR merging, a review asking for
changes. Empty means only a person moves it.

The board's filters as the account and a saved set store them: each
key with the value that means "no filter". A stored dict keeps only
the keys set to something else; the title search is never stored.
The project is the scope every page shares (lib/project), not a filter.

Each page a saved filter set can belong to, with its keys.

Prebuilt flows, recommended first. The key persists on the flow line
(WorkflowSteps.template_key), so rename a template, never re-key it.
Roles, link_labels and link_carries are optional per template.

A review wanting changes takes this arrow, a person's or AI's.

The four roles. ApplyTemplate seeds these as Role nodes
(editable org data from then on); colors match the step each
role owns so the Roles tab echoes the canvas.

Unassigned and Validated are both `start`: validated but
unpicked work is still Backlog. Ready needs a due date and In
review a linked PR, whether a label or a person moves it.

Index-aligned with `links`, as are the carries and triggers.

What moves a task along the arrow without a person (see
TRANSITION_TRIGGERS). `link_github_labels` is each arrow's GitHub
label: what a label trigger waits for, and what crossing the
arrow writes for a repo with label sync; only `validated` stays.

What a role's AI can be responsible for. `needs` is what a task must
carry for a run ("pr": a linked pull request), `modes` how far the
result may go (comment only, or send the task back).

Caps on what one workspace's AI may do: runs per day, what one review
reads (files, changed lines, input tokens, file calls in flight), the
comments it posts and the length of a team's instructions.

What an agent may be given. A tool's kind is the access it needs: read
always, suggest and write only when the agent's access allows them.

Responsibility templates an agent starts from. `kind` names the flow line
step kind it usually wakes on; the page resolves it to this workspace's
steps. Only a read_pr plus comment_on_pr agent runs today (a review).

Bounds on what an agent's setup and canvas may hold.

Where an agent's model comes from: the workspace's own account with a
provider. `prefix` is what the model library needs before the model name;
the custom provider is any OpenAI-compatible endpoint the workspace names.

Kind -> legacy status. A move writes both, so insights, GitHub sync
and the assistant never have to learn what a step is.

Legacy status -> kind, for placing tasks that carry no step_id.
