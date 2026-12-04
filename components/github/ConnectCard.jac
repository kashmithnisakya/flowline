glob PERMISSIONS: list[list[str]] = [
    ["read", "Read issues and pull requests in the repositories you pick"],
    ["read", "Receive events when they change, so cards stay current"],
    ["write", "Write to an issue only when you create, close or reopen one from a task"],
    ["write", "Post a review on a pull request when a role's AI code review runs"],
];

def:pub ConnectCard(starting: bool, missing: list[str], onInstall: Callable[[], any]) -> JsxElement;
