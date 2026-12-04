# signup

Turns a failed signup into one short line for the form. The server's own
text is never shown: it names policies and internals, and the runtime drops
the error code, so the message is matched by its wording.

## signupProblem

Fallbacks by status: a rejected request is the user's input, the rest is ours.
