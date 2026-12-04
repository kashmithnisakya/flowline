def:pub ProviderCard(
    provider: ProviderView,
    secretsReady: bool,
    busy: bool,
    onSave: Callable[[str, str, str, str], any],
    onTest: Callable[[str], any],
    onRemove: Callable[[str], any],
) -> JsxElement;
