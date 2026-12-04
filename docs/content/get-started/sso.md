# Single sign-on

Email and password sign-up works with no setup. Google and GitHub
sign-in each need an OAuth client from that provider. The accounts plugin
neojac builds into the server does the round trip; flowline's sign-in page
only draws the buttons.
{ .fl-lede }

## How the round trip works

```mermaid
sequenceDiagram
    autonumber
    participant B as Browser
    participant A as flowline
    participant P as Google or GitHub
    B->>A: GET /__jac/auth/ (what signing in takes)
    A-->>B: The ways offered, each with where it sends the browser
    B->>P: Leave for the provider, sign in and approve
    P-->>B: 302 to ORIGIN/__jac/auth/{provider}?code=...&state=...
    B->>A: GET /__jac/auth/{provider} (the way back, a page of the server's own)
    B->>A: POST /__jac/auth/{provider} with the code and what the tab kept
    A->>P: Exchange the code for who the person is
    A-->>B: A session token
    Note over B: The page keeps the session and returns to where the person left from
```

The browser keeps a verifier when it leaves, the provider is given its hash
(PKCE), and the `state` is signed over it and lasts 10 minutes, so a link to
the way back that is opened in another browser signs no one in.

!!! note "A provider account is its own account"

    The account is the provider's user (`github:<id>` or `google:<id>`), not
    the account of an email address that happens to match: nothing joins
    accounts by their address. Someone who signed up with an email and
    password and later uses a provider's button gets a second, empty
    workspace.

## Register the OAuth clients

The redirect URL each provider must allow is the server's own way back on your
public origin:

```text
<ORIGIN>/__jac/auth/google
<ORIGIN>/__jac/auth/github
```

`ORIGIN` includes the scheme, for example `http://127.0.0.1:8000` locally or
`https://flowline.example.com` in production. Register one client per origin,
or add every origin you use to the same client.

=== "Google"

    1. Open <https://console.cloud.google.com/apis/credentials> and create an
       **OAuth client ID** of type **Web application**.
    2. Add `<ORIGIN>/__jac/auth/google` under **Authorized redirect URIs**.
    3. Copy the client id and secret into `.env`, with the origin:

        ```bash
        SSO_GOOGLE_CLIENT_ID=...apps.googleusercontent.com
        SSO_GOOGLE_CLIENT_SECRET=...
        JAC_AUTH_ORIGIN=https://flowline.example.com
        ```

    Google has no callback of its own to fall back on, so without
    `JAC_AUTH_ORIGIN` it is not offered.

=== "GitHub"

    1. Open <https://github.com/settings/developers> and create a **New OAuth
       App**.
    2. Set **Authorization callback URL** to `<ORIGIN>/__jac/auth/github`.
    3. Generate a client secret and copy both values into `.env`:

        ```bash
        SSO_GITHUB_CLIENT_ID=...
        SSO_GITHUB_CLIENT_SECRET=...
        ```

    With `JAC_AUTH_ORIGIN` set the server names that callback to GitHub
    itself; without it, GitHub sends people to the callback the OAuth app
    registers.

    This OAuth app only proves who someone is. It is **not** the GitHub App
    the integration uses: the sign-in token is discarded, so reading issues
    needs its own credential. See [Connect GitHub](github-app.md).

Restart the server after exporting the variables:

```bash
set -a; . ./.env; set +a
neojac run flowline
```

## What the configuration looks like

There is none in the project. The four values and the origin are read from the
environment where the program runs and are never written in `jac.toml`:

| Variable | Is |
| --- | --- |
| `SSO_GOOGLE_CLIENT_ID`, `SSO_GOOGLE_CLIENT_SECRET` | The Google OAuth client's id and secret |
| `SSO_GITHUB_CLIENT_ID`, `SSO_GITHUB_CLIENT_SECRET` | The GitHub OAuth app's id and secret |
| `JAC_AUTH_ORIGIN` | Where callers reach the app, with the scheme |

`neojac docs apps/server` describes the accounts plugin's settings in full.

## Notes and troubleshooting

- **Only configured providers get a button.** `components/auth/SsoButtons.jac`
  asks the server what signing in takes (`ssoWays` in `lib/auth.jac`) and draws
  a button for each way that sends the browser to another service. The browser
  remembers the answer, so a return visit draws the buttons at once, and asks
  again once per tab session.
- **The Google button is missing but GitHub's shows.** `JAC_AUTH_ORIGIN` is
  not set where the program runs.
- **A sign-in the server refuses.** When starting a provider's sign-in
  fails, the page says "sign-in isn't set up on this server. Use email
  instead." in place of a raw error.
- **`redirect_uri_mismatch` from the provider.** The registered callback does
  not match `<ORIGIN>/__jac/auth/<provider>` exactly: check the scheme, the
  port and a trailing slash, and that `JAC_AUTH_ORIGIN` was exported before
  the server started.
- **Attempts are limited** to 30 in each 15 minutes from one client address.
