def:pub LimitsCard(
    models: list[list[str]],
    defaultModel: str,
    dailyTokens: int,
    tokensToday: int,
    busy: bool,
    onSave: Callable[[str, int], any],
) -> JsxElement;
