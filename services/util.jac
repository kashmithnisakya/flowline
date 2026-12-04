import datetime;
import uuid;

def now_iso -> str;
def minutes_since(stamp: str) -> float;
def shift_day(iso: str, days: int) -> str;
def short_id -> str;
def iso_day(value: str) -> str;

def today_iso -> str;
def clean_tags(raw: list[str]) -> list[str];
def page_bounds(page: int, page_size: int, fallback: int, cap: int) -> tuple[int, int, int, int];
def done_cutoff(done_days: int) -> str;
def done_day(t: Task) -> str;
def moved_to_done(t: Task) -> bool;
def ensure_tallies(holder: Root);
def ensure_history(holder: Root);
def ensure_keys(holder: Root) -> bool;
def order_working(rows: list[Task]);
def ensure_arrows(holder: Root);

def renamed_arrow(t: dict[str, str]) -> dict[str, str];
