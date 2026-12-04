# layout

flowline - root layout. App pages get the left sidebar at md and up, and a
header over a bottom tab bar below it; the ⌘K palette and Ask (docked at
1280px and up, a sheet below) sit over both. /setup gets the setup bar only.
Login state and the cached workspace name are read at render, so the first
render is the real chrome and a page mounts once.

Implementations for the root layout.

## Shell

Not `themePref`: its generated setter would shadow the imported
setThemePref (issue #131). `wide` docks Ask; `narrow` is below md.

Capture runs ahead of the router's own listener, which renders the new page.

Every page but the landing page and sign-in needs a session: without a
stored token the layout draws nothing and goes to /login. The token is
read at render, not from `loggedIn`, so a session that ended on this page
is seen at the next render.

A new page opens at its top. Before paint and before the page's own effects,
so a section's deep link still lands; Back and Forward keep what the browser
restores. Instant, because the page's scroll-behavior is smooth.

Leaving /setup rereads the name the wizard just saved.

## Shell.loadMe

The organization name and the signed-in identity, through the one
account read of this page load (lib/session.jac's fetchMe).

A dead token ended the session inside fetchMe: nothing to show, so an
app page goes to sign-in. Flipping `loggedIn` here would remount the page
under it (the login page lost its note).

An email first, then any other login value, then the SSO provider.
