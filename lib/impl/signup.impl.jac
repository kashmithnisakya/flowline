impl signupProblem(res: any) -> str {
    said: str = str(res["error"] if res["error"] else "").lower();
    for pair in SIGNUP_REASONS {
        if pair[0] in said {
            return pair[1];
        }
    }
    if res["status"] == 400 or res["status"] == 422 {
        return "Check your email and password, then try again.";
    }
    return "We couldn't create your account right now. Try again.";
}
