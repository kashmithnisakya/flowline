impl note_run(
    key: str, outcome: str, ms: int, workspace: str, tokens_in: int, tokens_out: int, cost: float
) {
    try {
        RUNS.labels(key=key, outcome=outcome).inc();
        SECONDS.labels(key=key).observe(ms / 1000.0);
        if tokens_in {
            TOKENS.labels(direction="in").inc(tokens_in);
        }
        if tokens_out {
            TOKENS.labels(direction="out").inc(tokens_out);
        }
        if cost > 0 {
            COST.labels(workspace=workspace).inc(cost);
        }
    } except Exception as e {
        log.warning("ai metrics: " + str(e));
    }
}
