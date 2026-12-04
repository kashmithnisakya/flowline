def dayFill(count: int) -> str;

def DayStrip(byDay: list[int], dayNames: list[str], todayIndex: int) -> JsxElement;

def:pub PeopleUpdates(
    rows: list[dict[str, any]],
    dayNames: list[str],
    todayIndex: int,
    placeholder: bool = False,
    placeholderRows: int = 5,
) -> JsxElement;
