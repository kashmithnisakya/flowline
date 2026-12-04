impl clampWidth(idx: int, w: float) -> int {
    lo = MIN_TITLE if idx == 0 else MIN_WIDTH;
    hi = MAX_TITLE if idx == 0 else MAX_WIDTH;
    n = int(w);
    if n < lo {
        n = lo;
    }
    if n > hi {
        n = hi;
    }
    return n;
}

impl loadWidths -> list[int] {
    out: list[int] = [];
    try {
        raw = localStorage.getItem(COLUMN_WIDTHS_KEY) or "";
        kept: any = JSON.parse(raw) if raw else [];
        if len(kept) == len(DEFAULT_WIDTHS) {
            out.append(0 if int(kept[0]) <= 0 else clampWidth(0, float(kept[0])));
            for j in range(1, len(kept)) {
                out.append(clampWidth(j, float(kept[j])));
            }
            return out;
        }
    } except Exception as e {
        out = [];
    }
    for w in DEFAULT_WIDTHS {
        out.append(w);
    }
    return out;
}

impl keepWidths(widths: list[int]) {
    try {
        localStorage.setItem(COLUMN_WIDTHS_KEY, JSON.stringify(widths));
    } except Exception as e {
        return;
    }
}

impl applyWidths(widths: list[int]) {
    title = widths[0];
    cols = "28px minmax(0," + ((str(title) + "px") if title > 0 else "1fr") + ")";
    tight = cols;
    for j in range(1, len(widths)) {
        cols = cols + " " + str(widths[j]) + "px";
        if j != GITHUB_COLUMN {
            tight = tight + " " + str(widths[j]) + "px";
        }
    }
    tail = " minmax(40px,1fr)" if title > 0 else " 40px";
    document.documentElement.style.setProperty("--row-cols", cols + tail);
    document.documentElement.style.setProperty("--row-cols-tight", tight + tail);
}

impl dropWidths {
    try {
        localStorage.removeItem(COLUMN_WIDTHS_KEY);
    } except Exception as e {
        return;
    }
}

impl resetWidths {
    dropWidths();
    w: any = window;
    w.dispatchEvent(new(w.CustomEvent, "flowline:columns"));
}

impl headWidth(idx: int) -> float {
    doc: any = document;
    head: any = doc.querySelector("[data-board-heads] [data-head='" + str(idx) + "']");
    return float(head.getBoundingClientRect().width) if head else 0.0;
}

impl fitWidth(idx: int) -> int {
    widest = 0.0;
    doc: any = document;
    cells: any = doc.querySelectorAll("[data-col='" + str(idx - 1) + "']");
    for el in cells {
        span_range: any = doc.createRange();
        span_range.selectNodeContents(el);
        width = float(span_range.getBoundingClientRect().width);
        if width > widest {
            widest = width;
        }
    }
    return clampWidth(idx, widest + 6.0);
}
