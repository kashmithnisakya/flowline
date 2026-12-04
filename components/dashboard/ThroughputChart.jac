def:pub ThroughputChart(
    labels: list[str],
    finished: list[int],
    added: list[int],
    pending: bool = False,
    failed: bool = False,
    onRetry: any = None,
) -> JsxElement;
