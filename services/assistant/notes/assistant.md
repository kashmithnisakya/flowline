# assistant

The assistant: byLLM over a deterministic snapshot. Hard-won constraints:
NO tools/ReAct or streaming (graph-reading tools and nested `root spawn` come
back empty), NO `:pub` (bare walkers require a JWT), and the model NEVER
writes: propose_action returns a suggestion the UI applies via normal walkers.

------------------------------------------------------------------ LLM shapes

---------------------------------------------------------------- LLM surface

`sem` is the prompt the model actually sees, so every LLM-visible thing gets one.

------------------------------------------------------------------- walkers
Bare (JWT-required) by design. build_snapshot is a plain def, never a spawn.

## ASSISTANT_RULES

Said to the model before each function's own `sem`: who it is, that it
answers from the snapshot alone, and that people are written about in the
third person. `ANSWER_RETRIES` is how many times a reply that does not fit
its type is sent back to be corrected. Which model answers is not said here:
`jac.toml` names the `openai` plugin and its model, `JAC_LLM_MODEL` names
another where the server runs, and the key is `OPENAI_API_KEY`.

## AssistantReply

What the one composer gets back: an answer, or a change to confirm.

## _llm_failed

The model call is the one part of the assistant outside the app's control
(key, credits, network). Log the cause for the operator here; the client only
ever gets an empty report, so nothing about keys or billing reaches a browser.

## checked_proposal

Never let a hallucinated column or priority reach the board.

## AskOrPropose.message

The composer's one entry point: decides whether the message is a question
or a board change, then answers or proposes. Like ProposeAction it only
suggests: the client applies a proposal through the ordinary walkers.

## ProposeAction.instruction

Returns a suggestion only. The client confirms it and then calls the
ordinary CreateTask / MoveTask walkers, so the model never mutates.

NOTE: not `request`, the serve layer reserves that name for the HTTP
request object and the body field never reaches the walker.
