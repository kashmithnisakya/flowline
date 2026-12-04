impl usernameFor(email: str) -> str {
    stem = "";
    for ch in email.split("@")[0].lower() {
        if ch.isalnum() or ch in "._-" {
            stem = stem + ch;
        }
    }
    stem = stem.lstrip("._-")[:USERNAME_MAX] or "user";
    tail = "";
    for i in range(6) {
        tail = tail + SUFFIX[int(Math.floor(Math.random() * len(SUFFIX)))];
    }
    return stem + "-" + tail;
}

impl way(name: str) -> any {
    asks: any = await sign_in_asks();
    if asks is None {
        return None;
    }
    for a in asks.actions {
        if a.name == name {
            return a;
        }
    }
    return None;
}

impl jacIsLoggedIn -> bool {
    return bool(__getLocalStorage("jac_token"));
}

impl jacLogout {
    try {
        await sign_out();
    } except RemoteError as e {
        return;
    }
}

impl jacLogin(email: str, password: str) -> bool {
    action = await way("login");
    if action is None {
        return False;
    }
    try {
        await sign_in_with(action, {"username": email, "password": password});
        return True;
    } except RemoteError as e {
        return False;
    }
}

impl jacSignup(email: str, password: str) -> dict[str, any] {
    action = await way("register");
    if action is None {
        return {"success": False, "status": 403, "error": "this app makes no new accounts"};
    }
    try {
        await sign_in_with(
            action, {"username": usernameFor(email), "email": email, "password": password}
        );
        return {"success": True, "status": 200, "error": ""};
    } except RemoteError as e {
        return {"success": False, "status": 400, "error": str(e.detail)};
    }
}

impl signedInName -> str {
    me: any = await signed_in_account();
    if me is None {
        return "";
    }
    return str(me.name or me.user or "");
}

impl ssoWays -> list[dict[str, str]] {
    asks: any = await sign_in_asks();
    found: list[dict[str, str]] = [];
    if asks is None {
        return found;
    }
    for a in asks.actions {
        if a.redirect {
            found = found + [{"key": str(a.name), "label": str(a.label)}];
        }
    }
    return found;
}

impl ssoStart(key: str) {
    action = await way(key);
    if action is not None {
        await sign_in_with(action, {});
    }
}
