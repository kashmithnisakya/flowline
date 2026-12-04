impl Busy(active: bool, className: str = "") -> JsxElement {
    has shown: bool = False;

    useEffect(
        lambda -> any {
            timer: any = 0;
            if active {
                timer = window.setTimeout(lambda { shown = True; }, 300);
            } else {
                shown = False;
            }
            return lambda {
                if timer {
                    window.clearTimeout(timer);
                }
            };
        },
        [active],
    );

    return <span
        className={"inline-flex size-3.5 shrink-0 items-center justify-center text-muted-foreground " + className}
        role="status"
        aria-label={"Updating" if shown else None}
    >
        {
            if shown {
                <Spinner key="sp" />
            }
        }
    </span>;
}
