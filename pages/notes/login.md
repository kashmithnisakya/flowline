# login

flowline - sign in and sign up: the form on the left, a dark band with the flow
line on the right. Signup asks for credentials only; the setup wizard names the
workspace. jacSignup does NOT create a session: sign up, check success, then log
in. The submit button stays enabled and validation shows under its field.

Implementations for the sign-in and sign-up page.

## LoginPage

A stored token is checked before the page redirects on it, and the
form waits for the answer, so a dead token never bounces through
the board and a live one never flashes the form.

The landing page links here as /login?mode=signup.

A 401 wipes the token and hard-reloads; this marker is what tells
us the visitor was signed in a moment ago rather than arriving cold.

## LoginPage.switchMode

Keep the address in step so a reload or a shared link opens this mode.

## LoginPage.submit

The profile starts empty on purpose: the setup wizard asks for
the workspace name. jacSignup still needs the argument.

A fresh session: the header's cached workspace name may belong
to whoever signed in here last.

Marker for the session-expired notice: a 401 clears the JWT
and reloads, and this is how /login knows it was a timeout.

A new account goes straight to the wizard, not via the board.
