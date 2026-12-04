# Authentication

Accounts, sessions and sign-in are provided by the accounts plugin
neojac builds into the server, not by flowline's walkers. One account is one
organization, and its token is what scopes every walker call to that
organization's graph.
{ .fl-lede }

## Register

```bash
curl -X POST http://127.0.0.1:8000/__jac/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username": "lead-acme", "email": "lead@example.com", "password": "a-long-passphrase"}'
```

Registering signs the caller in: the reply carries the session token.

```json
{ "ok": true, "data": { "user": "lead-acme", "token": "<64 hex digits>" } }
```

| Field | Rule |
| --- | --- |
| `username` | 3 to 32 of `a-z`, `0-9`, `.`, `_` and `-`, starting with a letter or a digit, compared lowercased. It is never an email address. |
| `email` | Optional. When given it must be an email address, and it is unique like the user name. |
| `password` | At least 8 characters. |

A refusal is `400` with the reason in `detail`, for example
`that username or email is taken`.

!!! note "What flowline's own sign-up sends"

    The sign-up form asks for an email and a password only. The client makes
    the user name itself, from the part of the email before the `@` plus six
    random characters (`usernameFor` in `lib/auth.jac`), and registers it
    together with the email. People then sign in with their email, which
    `login` takes in place of the user name.

## Log in

```bash
curl -X POST http://127.0.0.1:8000/__jac/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username": "lead@example.com", "password": "a-long-passphrase"}'
```

`username` takes the user name or the account's email. The response carries
the token:

```json
{ "ok": true, "data": { "user": "lead-acme", "token": "<64 hex digits>" } }
```

Send it on every walker call:

```http
Authorization: Bearer <token>
```

A wrong password and an unknown account are answered alike
(`incorrect username or password`).

## Sessions

```bash
curl http://127.0.0.1:8000/__jac/auth/me -H "Authorization: Bearer $TOKEN"
curl -X POST http://127.0.0.1:8000/__jac/auth/logout -H "Authorization: Bearer $TOKEN"
```

| Request | Reply's `data` |
| --- | --- |
| `GET /__jac/auth/` | What signing in takes: the fields to give and the ways (`register`, `login`, and `github` or `google` where they are set up) |
| `GET /__jac/auth/me` | `{"user": ..., "checked": ..., "mails": ...}` for the token's account, or `401` for a caller no one knows |
| `POST /__jac/auth/logout` | `null`; the session is ended |

A token is 32 random bytes in hex, and the server keeps only its hash. A
session lasts a week. There is no refresh call: sign in again when it ends.

## Limits

Attempts are counted in each 15 minutes, and one past the limit is answered
`429` with a `Retry-After` header:

| What | Limit |
| --- | --- |
| Sign-ins for one user name from one client address | 5 |
| Sign-ins from one client address | 30 |
| Registrations from one client address | 10 |

A request's client is the address its connection came from. Behind a gateway
that is the gateway's for every caller, so tell the server which header the
gateway writes the real address into, with `JAC_TRANSPORT_CLIENT_HEADER`
([Configuration](../get-started/configuration.md#where-the-app-is)).

## The organization's name

An account keeps no profile, so the organization's name is data in the
account's own graph: one `Organization` node under its root. The setup wizard
writes it and the Organization form in Workspace renames it.

::: walker GetOrganization h3

**Reports** one `OrganizationView`, `{"name": "..."}`. An account that never
saved a name reports `""`, and the read creates nothing.

::: walker SaveOrganization h3

**Reports** the saved `OrganizationView`. The name is trimmed and cut at 120
characters; the first save makes the node.

```bash
curl -X POST $API/services.workspace.workspace/SaveOrganization \
  -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
  -d '{"fields": {"name": "Acme Robotics"}}'
```

## Single sign-on

Google and GitHub sign-in are ways the accounts plugin offers when the server
runs with that provider's OAuth client. They are done at the provider, so they
have no JSON call of their own to start them: `GET /__jac/auth/` lists each
with the address it sends the browser to.

| Method | Path | Purpose |
| --- | --- | --- |
| `GET` | `/__jac/auth/{github,google}` | The provider's redirect target: a page of the server's own, which finishes the sign-in and returns to where the person left from |
| `POST` | `/__jac/auth/{github,google}` | What that page posts: the provider's `code` and `state`, with what the tab kept. Answers a session like `login`. |

A provider that is not set up is not among the ways. Setup is on
[Single sign-on](../get-started/sso.md).

## Other account endpoints

The plugin also serves a mailed link that checks an account's address
(`/__jac/auth/check`) and one that sets a forgotten password
(`/__jac/auth/forgot`, `/__jac/auth/reset`), and a sign-in for a program that
shows no page (`/__jac/auth/device`). The mailed links exist only where the
server is set up to send mail; flowline's UI offers none of them today, and
the routes refuse with `this app mails no links` until mail is configured.
`neojac docs apps/server` describes them.

!!! note "Members are not accounts"

    The people on the roster never sign in. Only the organization's account
    holds credentials; the roster is data in its graph.
