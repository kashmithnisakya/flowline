impl niceTop(values: list[int]) -> int {
    peak = 0;
    for v in values {
        if v > peak {
            peak = v;
        }
    }
    if peak <= 2 {
        return 2;
    }
    step = 1;
    while step * 10 <= peak {
        step = step * 10;
    }
    for m in [12, 15, 20, 25, 30, 40, 50, 60, 80, 100] {
        top = m * step // 10;
        if (m * step) % 10 == 0 and top >= peak and top % 2 == 0 {
            return top;
        }
    }
    return 10 * step;
}

impl YAxis(values: list[int], plotH: str) -> JsxElement {
    top = niceTop(values);
    return <div
        className={"relative w-7 shrink-0 text-right num text-xs text-subtle " + plotH}
        aria-hidden="true"
    >
        <span className="absolute right-0 top-0 -translate-y-1/2">{str(top)}</span>
        <span className="absolute right-0 top-1/2 -translate-y-1/2">{str(top // 2)}</span>
        <span className="absolute right-0 bottom-0 translate-y-1/2">0</span>
    </div>;
}

impl Gridlines -> JsxElement {
    return <div className="pointer-events-none absolute inset-0" aria-hidden="true">
        <div className="absolute inset-x-0 top-0 border-t border-border-subtle" />
        <div className="absolute inset-x-0 top-1/2 border-t border-border-subtle" />
        <div className="absolute inset-x-0 bottom-0 border-t border-border-strong" />
    </div>;
}

impl XLabels(labels: list[str], gutter: str) -> JsxElement {
    n = len(labels);
    step = 1 if n <= 8 else (2 if n <= 16 else 4);
    return <div className={"mt-2 flex num text-xs text-subtle " + gutter} aria-hidden="true">
        {
            for (i, lab) in enumerate(labels) {
                <div
                    key={str(i)}
                    className={"flex-1 text-center whitespace-nowrap " + ("" if (n - 1 - i) % (step * 2) == 0 else "invisible sm:visible")}
                >{lab if (n - 1 - i) % step == 0 else ""}</div>
            }
        }
    </div>;
}
