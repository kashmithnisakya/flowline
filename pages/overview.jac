import from "@jac/runtime" { useState }
import from "react" { useEffect }

glob DAY_NAMES: list[str] = [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
];

glob LOADS: dict[str, any] = {},
     NEEDS_CAP: int = 6;

def inflight(key: str) -> any;

def clampInt(v: any, low: int, high: int, fallback: int) -> int;
def cachedShape -> dict[str, any];

def localIso(d: any) -> str;

def shiftDay(iso: str, delta: int) -> str;

def mondayOf(iso: str) -> str;
def lastOf(xs: list[any], n: int) -> list[any];

def:pub page -> JsxPage;
