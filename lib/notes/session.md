# session

Who is signed in and what their organization is called. The account is the
organization: its name is the workspace's `Organization` node, read with
`GetOrganization` and written with `SaveOrganization`, and the signed-in
account comes from the server's account service (lib/auth). The pages still
read one dict, `{profile: {org_name}, identities: [...]}`. One read per page
load: `fetchMe` keeps the in-flight promise and the answer in module state,
and a profile write or a session change drops them. It also keeps the last
known workspace name and account in localStorage, so the header, the
workspace rail and the Organization form paint them before the server
answers on the next load.

## STEPS_KEY

The first-load frames' shape caches (what the last visit of each page
looked like in this browser). Session-scoped like the name: dropped when
a session starts or ends, so another account never inherits them.

The account's board filters as this browser last saw them (lib/filters).

## readKey

The one account read of this page load: the promise while it is in
flight, then the answer ({profile, identities}). A dict cell, not a
`has`: every mount and page shares it.

## forgetMe

Drop the memoised answer: the next reader fetches again.

## forgetSession

A session starting (login, SSO callback) or ending (sign out) drops the
caches, so another account's name or page shapes never show first.

## readMe

Asks who is signed in, then reads the organization; {} when logged out or
on error, and only a good answer is kept, so a failed read is retried by the
next caller. No account behind the stored token (expired, or from a store
that is gone) ends the session, and the login page's `flowline_session`
marker says it expired. The identity shown is the email this browser signed
in with (an account's own name is a generated user name).

## fetchMe

`readMe`'s answer, read once per page load: concurrent callers share the
in-flight promise (a `shared` one of lib/run, since a coroutine can be
awaited once).

No token, no session: nothing to read and nothing for a 401 to end.

## checkSession

True when a token is stored and the server still takes it. `jacIsLoggedIn`
only sees that a token exists; this asks the server (the same read the
layout makes). A network error keeps the session: only an answer with no
account ends it.

## fetchProfile

The account's profile dict ({} when logged out or on error).

## patchProfile

Saves the organization's name (`org_name`, the one profile key there is)
with `SaveOrganization`.

The setup wizard and the Organization form both land here, so the
cache follows a rename without either page knowing about it, and
the memoised profile is dropped for the next reader, with the
workspace view (the org rename path).

## fetchOrgName

The organization name shown in the nav, or "" if never set.
