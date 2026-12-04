glob SIGNUP_REASONS: list[list[str]] = [
    ["is taken", "That email already has an account. Try signing in."],
    ["isn't an email address", "Enter a full email address, like you@company.com."],
    ["too many attempts", "Too many tries from this network. Wait a few minutes, then try again."],
    [
        "makes no new accounts",
        "This server is not taking new accounts. Ask whoever runs it for one.",
    ],
    ["too common", "That password is too easy to guess. Choose a less common one."],
    ["too short", "That password is too short. Use at least 8 characters."],
    ["username or email", "Your password can't contain your email."],
];
def:pub signupProblem(res: any) -> str;
