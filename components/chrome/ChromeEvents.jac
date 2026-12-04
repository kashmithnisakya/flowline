import from "react" { useEffect }

def:pub ChromeEvents(
    onRenamed: Callable[[str], any],
    onTheme: Callable[[], any],
    onAsk: Callable[[], any],
    onWide: Callable[[bool], any],
    onNarrow: Callable[[bool], any],
) -> JsxElement;
