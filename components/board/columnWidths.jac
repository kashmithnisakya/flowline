glob:pub COLUMN_WIDTHS_KEY: str = "flowline-board-columns-v2",
         DEFAULT_WIDTHS: list[int] = [0, 88, 84, 84, 132],
         GITHUB_COLUMN: int = 3,
         MIN_WIDTH: int = 48,
         MAX_WIDTH: int = 360,
         MIN_TITLE: int = 160,
         MAX_TITLE: int = 1200;
def:pub clampWidth(idx: int, w: float) -> int;

def:pub loadWidths -> list[int];

def:pub keepWidths(widths: list[int]);
def:pub applyWidths(widths: list[int]);

def dropWidths;
def:pub resetWidths;
def:pub headWidth(idx: int) -> float;
def:pub fitWidth(idx: int) -> int;
