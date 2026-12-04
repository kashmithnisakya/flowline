impl RoadmapTimeline(
    fromDate: str,
    weeks: int,
    today: str,
    groups: list[dict[str, any]],
    onOpen: Callable[[str], any],
    placeholder: int = 0,
) -> JsxElement {
    has scroller: Ref[any] = Ref();

    origin = dayNumber(fromDate);
    total = weeks * 7;
    lastDay = isoOfDay(origin + total - 1);
    todayFrac = (dayNumber(today) - origin + 0.5) * 1.0 / total;
    showToday = today >= fromDate and today <= lastDay;
    win: dict[str, any] = {
        "origin": origin,
        "total": total,
        "fromDate": fromDate,
        "lastDay": lastDay,
        "today": today,
        "showToday": showToday,
        "todayLeft": str(todayFrac * 100.0) + "%",
    };
    shape = ",".join([str(len(g["items"])) for g in groups]);
    useEffect(
        lambda {
            if placeholder == 0 and len(groups) > 0 {
                try {
                    localStorage.setItem(ROADMAP_SHAPE_KEY, "[" + shape + "]");
                } except Exception as e {
                    console.warn("The roadmap shape is not kept in this browser", e);
                }
            }
        },
        [shape, placeholder],
    );
    useEffect(
        lambda {
            el: any = scroller.current;
            if el and el.scrollWidth > el.clientWidth {
                label: any = el.querySelector("[data-roadmap-label]");
                labelW = label.offsetWidth if label else 0;
                x = (el.scrollWidth - labelW) * todayFrac - (el.clientWidth - labelW) / 3;
                el.scrollLeft = x if showToday and x > 0 else 0;
            }
        },
        [fromDate],
    );

    return <div ref={scroller} className="surface overflow-x-auto overscroll-x-contain rounded-xl">
        <div className="relative min-w-[820px] sm:min-w-[960px]">
            <RoadmapAxis fromDate={fromDate} weeks={weeks} today={today} />
            <div className="relative">
                <WeekLines origin={origin} weeks={weeks} />
                {
                    if placeholder > 0 {
                        <RoadmapSkeleton key="ph" fallback={placeholder} />
                    }
                }
                {
                    for g in groups {
                        <RoadmapGroup key={g["key"]} group={g} win={win} onOpen={onOpen} />
                    }
                }
            </div>
        </div>
    </div>;
}
