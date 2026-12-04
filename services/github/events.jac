import logging;

glob log: logging.Logger = logging.getLogger("flowline.github"),
     QUEUED_EVENTS: list[str] = [
         "issues",
         "pull_request",
         "pull_request_review",
         "sub_issues",
         "installation",
         "installation_repositories",
     ];

def outcome(kind: str, detail: str = "") -> dict[str, any];

@restspec(protocol=APIProtocol.WEBHOOK, scheme="github")
walker:prot GithubEvent {
    has event: str = "",
        delivery: str = "",
        action: str = "",
        installation: dict[str, any] = {},
        repository: dict[str, any] = {},
        issue: dict[str, any] = {},
        pull_request: dict[str, any] = {},
        sender: dict[str, any] = {},
        review: dict[str, any] = {},
        sub_issue: dict[str, any] = {},
        parent_issue: dict[str, any] = {},
        sub_issue_repo: dict[str, any] = {},
        parent_issue_repo: dict[str, any] = {},
        repositories_removed: list[dict[str, any]] = [],
        reports: list[dict[str, any]] = [];

    def event_kind -> str;

    can receive with Root entry;
}

walker:prot DrainGithubEvents {
    has reports: list[dict[str, any]] = [];

    can drain with Root entry;
}
