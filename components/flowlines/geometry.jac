glob NODE_W: float = 176.0,
     NODE_H: float = 96.0,
     ZOOM_MIN: float = 0.3,
     ZOOM_MAX: float = 2.0,
     ZOOM_STOPS: list[float] = [0.3, 0.4, 0.5, 0.6, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0],
     DETAIL_LOW: float = 0.6,
     DETAIL_HIGH: float = 1.4,
     NODE_PAD_Y: float = 8.0,
     NAME_LH: float = 20.0,
     META_LH: float = 18.0,
     ROW_LH: float = 17.0,
     RULE_H: float = 9.0,
     MIN_NODE_W: float = 88.0,
     MAX_NODE_W: float = 240.0,
     PORT_ZONE: float = 10.0,
     CHIP_H: float = 20.0,
     CHIP_PAD_X: float = 6.0;
def stepXY(s: StepView, live: dict[str, list[float]]) -> list[float];

def detailOf(z: float) -> str;

def nextStop(z: float, dirn: int) -> float;

def clampZoom(v: float) -> float;
def nodeTitles(s: StepView, stepTitles: dict[str, list[str]]) -> list[str];

def nodeHeight(detail: str, shown: int, more: bool) -> float;
def nodeRects(
    steps: list[StepView],
    positions: dict[str, list[float]],
    z: float,
    stepTitles: dict[str, list[str]],
    ox: float,
    footH: float,
    need: dict[str, float] = {},
) -> dict[str, list[float]];
def hitRect(
    steps: list[StepView], rects: dict[str, list[float]], sx: float, sy: float
) -> dict[str, any];
def link(a: list[float], b: list[float], twoWay: bool) -> dict[str, any];
def cubicAt(p: list[float], t: float) -> list[float];

def overlapArea(a: list[float], b: list[float]) -> float;
def polySamples(pts: list[float]) -> list[list[float]];

def cubicSamples(p: list[float]) -> list[list[float]];
def placeChips(links: list[dict[str, any]], nodes: list[list[float]]) -> list[dict[str, any]];
