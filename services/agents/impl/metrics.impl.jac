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

impl allowed(said: str) -> bool {
    password = os.environ.get("GRAFANA_ADMIN_PASSWORD") or "";
    if not password or not said.startswith("Basic ") {
        return False;
    }
    expected = base64.b64encode(("admin:" + password).encode()).decode();
    return hmac.compare_digest(expected, said[6:].strip());
}

impl metrics(asked: Request) -> Response {
    if not os.environ.get("GRAFANA_ADMIN_PASSWORD") {
        return Response(status=404, ctype="text/plain", body=b"not found");
    }
    if not allowed(asked.headers.get("authorization", "")) {
        return Response(
            status=401,
            ctype="text/plain",
            body=b"unauthorized",
            headers={"WWW-Authenticate": "Basic realm=\"metrics\""},
        );
    }
    return Response(
        status=200, ctype="text/plain; version=0.0.4; charset=utf-8", body=generate_latest()
    );
}
