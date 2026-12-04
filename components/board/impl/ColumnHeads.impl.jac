impl ColumnHeads -> JsxElement {
    has widths: list[int] = loadWidths();
    useEffect(
        lambda -> any {
            w: any = window;
            onReset = lambda (e: any) { widths = loadWidths(); };
            w.addEventListener("flowline:columns", onReset);
            return lambda { w.removeEventListener("flowline:columns", onReset); };
        },
        [],
    );
    def resize(idx: int, w: float, save: bool) {
        title = widths[0];
        if title == 0 and idx != 0 {
            title = clampWidth(0, headWidth(0));
        }
        next_widths: list[int] = [];
        for (j, old) in enumerate(widths) {
            if j == idx {
                next_widths.append(clampWidth(idx, w));
            } elif j == 0 {
                next_widths.append(title);
            } else {
                next_widths.append(old);
            }
        }
        widths = next_widths;
        if save {
            keepWidths(next_widths);
        }
    }
    def fitColumn(idx: int) {
        if idx == 0 {
            next_widths: list[int] = [0];
            for j in range(1, len(widths)) {
                next_widths.append(widths[j]);
            }
            widths = next_widths;
            keepWidths(next_widths);
        } else {
            resize(idx, float(fitWidth(idx)), True);
        }
    }

    can with [widths] entry {
        applyWidths(widths);
    }
    return <div
        data-board-heads="true"
        className={"sticky top-14 z-30 hidden items-center gap-x-3 bg-bg-canvas px-2 py-1.5 text-[12px] font-medium text-text-tertiary lg:top-0 lg:grid " + GROUP_COLUMNS}
    >
        <span aria-hidden="true" />
        {
            for (i, label) in enumerate(LABELS) {
                <span key={"h" + str(i)} data-head={str(i)} className="relative min-w-0">
                    <ColumnHandle
                        label={label}
                        width={widths[i]}
                        lo={MIN_TITLE if i == 0 else MIN_WIDTH}
                        hi={MAX_TITLE if i == 0 else MAX_WIDTH}
                        onResize={lambda (w: float, save: bool) { resize(i, w, save); }}
                        onFit={lambda { fitColumn(i); }}
                    />
                    <span aria-hidden="true" className="block truncate">
                        <span data-col={str(i)}>{label}</span>
                    </span>
                </span>
            }
        }
        <span aria-hidden="true" />
    </div>;
}
