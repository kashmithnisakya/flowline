impl RoadmapEmpty(
    text: str, action: str, onToday: Callable[[], any], busy: bool = False
) -> JsxElement {
    return <div
        className="flex flex-col items-center gap-4 px-6 py-16 text-center"
        aria-busy={busy}
    >
        <p className="max-w-md text-[13px] text-text-secondary">{text}</p>
        {
            if action == "today" {
                <Button
                    key="today"
                    variant="outline"
                    size="sm"
                    className="h-8 rounded-md px-4"
                    onClick={lambda { onToday() }}
                >
                    Back to this week
                </Button>
            } elif action in LINKS {
                <Button key="link" size="sm" className="h-8 rounded-md px-4" asChild={True}>
                    <Link to={LINKS[action][0]}>{LINKS[action][1]}</Link>
                </Button>
            }
        }
    </div>;
}
