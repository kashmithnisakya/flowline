glob HATCH: str = "repeating-linear-gradient(135deg, var(--border-strong) 0 1px, transparent 1px "
         "5px)",
     TONE: dict[str, str] = {
         "late": "border-danger bg-transparent text-danger",
         "done": "border-border-subtle bg-bg-surface text-text-tertiary",
         "open": "border-border-strong bg-bg-selected text-text-primary",
     };

def:pub RoadmapBar(
    first: str,
    last: str,
    win: dict[str, any],
    who: str = "",
    late: bool = False,
    done: bool = False,
    blocked: bool = False,
) -> JsxElement;
