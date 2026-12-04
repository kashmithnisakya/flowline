# SsoButtons

Google and GitHub sign-in. A button renders only for a way of signing in
the server offers: lib/auth's `ssoWays` asks the account service what it
offers and keeps the ways that send the browser elsewhere. The account
service offers GitHub where the server runs with a GitHub OAuth app's
client ID and secret (`SSO_GITHUB_CLIENT_ID`, `SSO_GITHUB_CLIENT_SECRET`),
and Google with a Google client's and the app's origin (`JAC_AUTH_ORIGIN`).
The browser comes back signed in, to the page it left.

## PROVIDERS

Both mounts of a full page load share the one in-flight probe.

The last answer ("none" for no providers), so a return visit draws the
buttons at once; the session flag skips re-probing within one tab.

## cachedAnswer

The last probe's answer, or None when this browser never probed.

## probeAll

The offered ways that are among `PROVIDERS`, remembered for the next visit.
A failed ask counts as none.

## providerPhrase

Joins provider labels for a sentence: "Google", "Google or GitHub".

## SignUpMethods

The landing's sign-up sentence. It names providers only from an answer the
sign-in page already got, so the landing itself sends no probe.

## SsoButtons.start

Pending drives the spinner and disables both buttons; it stays set on
success because the browser is about to navigate away.

The mount probe already hid unconfigured providers; this catches a
server whose credentials went away since the page loaded.

Marker so a later 401 can tell a timeout from a cold arrival.
