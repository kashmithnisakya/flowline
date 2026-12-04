glob TAB: str = "h-[26px] rounded-[5px] px-2.5 text-[12.5px] ";

def:pub RunList(
    rows: list[AgentRunLine],
    attention: bool,
    hasMore: bool,
    loading: bool,
    busy: bool,
    aiEnabled: bool,
    onFilter: Callable[[bool], any],
    onMore: Callable[[], any],
    onRetry: Callable[[str], any],
    onCancel: Callable[[str], any],
) -> JsxElement;
