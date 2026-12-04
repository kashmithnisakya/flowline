glob AI_TABS: list[list[str]] = [
    ["agents", "Agents"],
    ["models", "Models and keys"],
    ["runs", "Runs and responsibilities"],
];

def:pub AiTabs(tab: str, onTab: Callable[[str], any]) -> JsxElement;
