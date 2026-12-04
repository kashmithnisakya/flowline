glob LANE_GUTTER: float = 176.0,
     LANE_COL_W: float = 208.0,
     LANE_PAD: float = 16.0,
     LANE_ROW_GAP: float = 14.0,
     LANE_NODE_H: float = 72.0,
     LANE_LABEL_W: float = 184.0,
     LANE_LABEL_NARROW: float = 128.0,
     PORT_STEP: float = 10.0,
     TRUNK_INSET: float = 6.0,
     TRUNK_STEP: float = 7.0,
     LANE_MIN_GAP: float = 24.0,
     LANE_ZOOM_CAP: float = 1.25,
     LANE_ZOOM_MIN: float = 0.45;
def shortHolders(names: list[str]) -> str;
def:pub laneLayout(
    steps: list[StepView],
    roles: list[RoleView],
    members: list[MemberView],
    boxW: float = 0.0,
    boxH: float = 0.0,
    gutterPx: float = -1.0,
    zoomHint: float = 0.0,
) -> dict[str, any];
def:pub laneFitCap(boxH: float, naturalH: float) -> float;
def:pub laneGaps(steps: list[StepView], colOf: dict[str, int], cols: int, z: float) -> list[float];
def:pub laneRects(
    steps: list[StepView],
    positions: dict[str, list[float]],
    colOf: dict[str, int],
    z: float,
    stepTitles: dict[str, list[str]],
    need: dict[str, float],
    originX: float,
) -> dict[str, any];
def runBlocked(
    steps: list[StepView],
    rects: dict[str, list[float]],
    x0: float,
    x1: float,
    y: float,
    a: str,
    b: str,
) -> bool;
def laneChannel(
    steps: list[StepView],
    rects: dict[str, list[float]],
    x0: float,
    x1: float,
    sr: list[float],
    tr: list[float],
    a: str,
    b: str,
) -> float;
def:pub laneWires(
    steps: list[StepView], rects: dict[str, list[float]], colGap: float, colOf: dict[str, int]
) -> list[dict[str, any]];
