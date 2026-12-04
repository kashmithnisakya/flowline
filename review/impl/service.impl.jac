impl review_ping -> dict[str, any] {
    return {
        "ok": True,
        "service": "pr_review",
        "at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
    };
}

impl failed(answer: dict[str, any], head_sha: str = "") -> ReviewOutcome {
    return ReviewOutcome(
        ok=False,
        error=str(answer.get("error") or "GitHub refused the call."),
        retryable=bool(answer.get("retryable")),
        head_sha=head_sha,
    );
}

impl review_pr(
    token: str,
    repo: str,
    pr_number: int,
    intent: str = "",
    instructions: str = "",
    mode: str = "comment",
    model: str = "",
    reviewed: list[str] = [],
    api_key: str = "",
    api_base: str = "",
) -> ReviewOutcome {
    pr = gh(token, "GET", "/repos/" + repo + "/pulls/" + str(pr_number));
    if not pr["ok"] {
        return failed(pr);
    }
    data: dict[str, any] = pr["data"];
    head = str((data.get("head") or {}).get("sha") or "");
    if str(data.get("state") or "") != "open" {
        return ReviewOutcome(
            ok=True, verdict="skipped", summary="The pull request is closed.", head_sha=head
        );
    }
    if head and head in reviewed {
        return ReviewOutcome(
            ok=True, verdict="skipped", summary="This commit was already reviewed.", head_sha=head
        );
    }
    done = run_review(
        token,
        repo,
        pr_number,
        intent,
        instructions,
        model,
        {"api_key": api_key, "api_base": api_base},
    );
    if not done["ok"] {
        return ReviewOutcome(
            ok=False, error=str(done["error"]), retryable=bool(done["retryable"]), head_sha=head
        );
    }
    found = done["findings"];
    blocking = len([f for f in found if f.severity == "blocking"]);
    posted = post_review(
        token,
        repo,
        pr_number,
        head,
        str(done["summary"]),
        found,
        done["skipped"],
        str(done["model"]),
        "REQUEST_CHANGES" if mode == "request_changes" and blocking else "COMMENT",
    );
    if not posted["ok"] {
        return ReviewOutcome(
            ok=False, error=str(posted["error"]), retryable=bool(posted["retryable"]), head_sha=head
        );
    }
    return ReviewOutcome(
        ok=True,
        verdict="request_changes" if blocking else "comment",
        summary=str(done["summary"]),
        comments=len(found),
        blocking=blocking,
        review_url=str(posted["url"]),
        head_sha=head,
        model=str(done["model"]),
        tokens_in=int(done["tokens_in"]),
        tokens_out=int(done["tokens_out"]),
        cost_usd=float(done["cost_usd"]),
    );
}
