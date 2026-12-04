glob PROVIDERS: list[dict[str, str]] = [
         {"key": "google", "label": "Google"},
         {"key": "github", "label": "GitHub"},
     ],
     PROBE: dict[str, any] = {"promise": None},
     SSO_CACHE: str = "flowline-sso",
     SSO_PROBED: str = "flowline-sso-probed";
def cachedAnswer -> list[str] | None;

def cachedProviders -> list[str];

def probedThisSession -> bool;

def rememberProviders(found: list[str]);
async def probeAll -> list[str];

def configuredProviders -> any;
def providerPhrase(found: list[str]) -> str;

def:pub SsoButtons(operation: str, onFailure: Callable[[str], any]) -> JsxElement;
def:pub SignUpMethods -> JsxElement;
