import from "@jac/runtime" { Link }

def:pub RunLine(
    run: AgentRunLine, busy: bool, onRetry: Callable[[str], any], onCancel: Callable[[str], any]
) -> JsxElement;
