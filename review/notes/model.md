# model

The answerer of the review's `by` functions: one request to the model a
workspace chose, made with that workspace's own key.

neojac's built-in `llm()` speaks to one model with one key, both the
deployment's (`jac.toml` and the environment). Flowline lets each workspace
bring its own provider, key and model, so the review asks through `KeyedModel`,
a class of its own that conforms to `By`. A call with no key of its own falls
back to `llm()`.

The model's name keeps the shape the workspace's settings give it:
`anthropic/<model>` for Anthropic, `openai/<model>` for a custom
OpenAI-compatible server (with `api_base`), and a bare name for OpenAI.

## KeyedModel

`creds` and `used` are passed whole by the `by` functions, so they are the
answerer's and never among the arguments the model is sent. `used` is the
caller's own count: each request adds its tokens to it.

A reply that does not decode as the result type is sent back to be corrected,
`OUTPUT_RETRIES` times.

## ProviderRefused

The provider will not answer this request however often it is asked: a bad
key, an unknown model, a request it rejects, or a model that declined.

## AnswerUnread

The model answered, and the answer never fitted the result type.

## closed

A JSON schema with every object closed (`additionalProperties: false`), which
Anthropic's structured outputs require.

## ask_anthropic

One Messages API request, its reply held to the result's schema with
`output_config.format`. No sampling parameters are sent: the API's current
version refuses them. For the models that take them, the request opts into
the API's server-side fallbacks, so a request a safety classifier declines is
answered by another model in the same call.

## ask_openai

One Chat Completions request. The schema is said in the instructions and the
reply asked for as a JSON object, which OpenAI and the servers that copy its
API both take.
