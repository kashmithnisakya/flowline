import from "sonner" { toast }
import from "react" { useEffect }

glob INSTALL_ONCE: dict[str, any] = {"pending": None},
     SYNC_ROUNDS: int = 6,
     LIVE_WINDOW_MINUTES: float = 60.0;
def shortStamp(iso: str) -> str;

def minutesSince(iso: str) -> float;
def timeAgo(iso: str) -> str;
def:pub GithubSection(
    openNonce: int = 0, syncKey: int = 0, onChanged: Callable[[], any] = None
) -> JsxElement;
