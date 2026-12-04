def:pub AccountMenu(
    orgName: str,
    account: str,
    themeChoice: str,
    onTheme: Callable[[str], any],
    onSignOut: Callable[[], any],
    card: bool = False,
) -> JsxElement;
