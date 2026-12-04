import from "@jac/runtime" { Link }

glob BUTTON: str = "inline-flex size-10 items-center justify-center rounded-full "
    "text-muted-foreground hover:bg-accent hover:text-foreground";

def:pub PhoneHeader(
    title: str,
    orgName: str,
    account: str,
    themeChoice: str,
    onSearch: Callable[[], any],
    onTheme: Callable[[str], any],
    onSignOut: Callable[[], any],
) -> JsxElement;
