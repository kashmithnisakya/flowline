glob LABEL: dict[str, str] = {"blocking": "Blocking", "warning": "Warning", "nit": "Nit"},
     APPROVE_HINT: str = (
         "GitHub refused the review (403). The GitHub App needs Pull requests: read and "
         + "write; ask an organization owner to approve the updated permissions in "
         + "Settings > GitHub Apps."
     );

def comment_body(f: any) -> str;

def review_body(
    summary: str, findings: list[any], skipped: list[str], model: str, inline: bool
) -> str;
def post_review(
    token: str,
    repo: str,
    pr_number: int,
    head_sha: str,
    summary: str,
    findings: list[any],
    skipped: list[str],
    model: str,
    event: str,
) -> dict[str, any];
