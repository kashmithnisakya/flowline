def:pub colX(i: int, n: int) -> float;

def:pub SeriesKey(color: str, bar: bool = False) -> JsxElement;
def:pub ChartTip(
    week: str, i: int, n: int, rows: list[dict[str, any]], prefix: str = "Week of "
) -> JsxElement;
