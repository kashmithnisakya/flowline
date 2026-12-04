# engine

The code review itself: collect the pull request's changed files, trim what
is not worth a model's time, review each file with byllm (four at a time),
keep only findings on lines the patch adds, then merge them into one review.
FLOWLINE_FAKE_LLM swaps the model for a fixed reviewer so the gates run
without one.

## CALL_TIMEOUT

A review's model is set per thread, so a model name never rides in the
prompt.

## slot

This thread's slot: the model and usage bucket of the review it works for,
and its own Model per model name (a Model's call parameters are not safe to
share between threads).

## reviewer

A workspace's own key is never cached: the Model lives for this call
and nothing else in this thread can reach it.

## note_usage

Count tokens and cost into the review this thread is working for.

## hook_usage

Once per process, on the first review: count usage, and bound every model
call. byllm passes no timeout on a non-streaming call, so litellm falls back
to its own request_timeout.

## added_lines

Line numbers in the new file that the patch adds.

## skip_reason

Why a file is left out of the review, or "" to review it.

## collect_files

The pull request's changed files, up to three pages of a hundred.

## trim

The files to review within the per-run budget, and the rest with reasons.

## fake_file

The fixed reviewer behind FLOWLINE_FAKE_LLM: an added line naming BUG is a
blocking finding, one naming TODO a warning.

## model_failure

A model failure as {"error", "retryable"}: a bad key or model, or an answer
that never parsed, is final; a timeout, a rate limit or an outage is not.

## run_review

Review the pull request: {"ok", "summary", "findings", "skipped", "model",
"tokens_in", "tokens_out", "cost_usd"} or {"ok": False, "error", "retryable"}.
