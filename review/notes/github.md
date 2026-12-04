# github

The review service's own GitHub calls, made with the installation token the
web app passes in. Separate from services/github/util.jac, which belongs to
the web app (it reads the workspace's graph); this one never does.

## gh

One GitHub call: {"ok", "status", "data"} or {"ok": False, "status",
"error", "retryable"}. A 5xx, a rate limit or a network failure is worth a
retry; anything else is not.
