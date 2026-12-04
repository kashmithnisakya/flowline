glob SCOPE_COLOR: str = "var(--series-active)",
     DONE_COLOR: str = "var(--series-done)";

def:pub BurnUpChart(labels: list[str], scope: list[int], done: list[int]) -> JsxElement;
