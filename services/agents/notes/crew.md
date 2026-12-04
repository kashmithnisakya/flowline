# crew

Agent walkers: an AI teammate that plays one role. An agent hangs under the
Agents box, so every jid-addressed write resolves the row and checks owned()
first. Setup (when, tools, access, prompt, model) and the drawn canvas are
saved here; the runner (runner.jac) is what runs an agent, and only a review
agent (read_pr and comment_on_pr) runs yet.

## setup_problem

Why this setup cannot be saved, as a refusal, or {} when it can. `f` holds
the walker's fields: name, role_id, event, tools, access, mode, prompt, rules
and model.

## model_ready

Is this agent's model one a connected provider offers right now?

## oldest_first

Oldest first; the jid breaks a tie so the order never changes between reads.

## ListAgents.reports

Every agent of the workspace, oldest first.

## SaveAgent.agent_id

Create or update an agent. An empty agent_id creates one. Setup only:
whether it is on is SetAgentEnabled's, and the canvas is SaveAgentCanvas's.

## SetAgentEnabled.agent_id

Switch an agent on or off. On needs a model whose provider has a key.

## SaveAgentCanvas.agent_id

Save the flow drawn for an agent. The canvas is its design; the runner
follows the agent's setup, not this graph, so nothing here widens access.

## DeleteAgent.agent_id

Delete an agent. Its past runs stay, as history.
