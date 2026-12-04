# keys

The workspace's own model accounts. Agents run on a key the workspace saves
here, never on Flowline's. A key is sealed with FLOWLINE_SECRETS_KEY before it
is stored, is never reported (only its last four characters are), and rides in
a run's call to the review service, which holds it for that call only. Also the
daily token budget those runs share.

## unseal

The key back, or "" when it cannot be opened (no secrets key, or one that
changed since the key was saved).

## base_problem

Why a custom endpoint may not be called, or "" when it may. The web app makes
this call for the workspace, so it must not reach inward: https only, no
credentials in the address, no loopback, private or link-local host.

## provider_credentials

What a run needs to call the model with the workspace's own key:
{"ok", "model", "api_key", "api_base"}, or {"ok": False, "error"}. The key
goes into the run's call and nowhere else.

## tokens_left

Is there budget left today? True when no budget was ever set.

## ListAiKeys.reports

The workspace's model accounts, models and token budget. Never a key.

## SaveProviderKey.provider

Save or replace a provider's key. A custom provider also names its
OpenAI-compatible address and model. The key is sealed before it is stored.

## RemoveProviderKey.provider

Forget a provider's key. Agents on that provider are switched off, and a
default model on it is cleared.

## TestProvider.provider

Ask the provider for its model list with the saved key. Reports only
whether it answered, never the key or the provider's own error text.

## SaveAiLimits.default_model

The default model for new agents and the daily token budget.
