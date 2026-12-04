# post

Post the review on the pull request: one review on the reviewed commit,
inline comments on the lines they name, the summary as its body. A review
GitHub refuses for a comment's line (422) is posted again with the findings
written into the body instead, so the team still gets it.

## post_review

{"ok": True, "url"} or {"ok": False, "error", "retryable"}.
