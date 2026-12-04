import os;
import requests;

glob API: str = (os.environ.get("GITHUB_API_BASE") or "https://api.github.com").rstrip("/");
def gh(
    token: str,
    method: str,
    path: str,
    params: dict[str, any] | None = None,
    payload: dict[str, any] | None = None,
) -> dict[str, any];
