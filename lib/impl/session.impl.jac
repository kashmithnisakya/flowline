impl readKey(key: str) -> str {
    try {
        return localStorage.getItem(key) or "";
    } except Exception as e {
        return "";
    }
}

impl cachedOrgName -> str {
    return readKey(ORG_KEY);
}

impl cachedAccount -> str {
    return readKey(ACCOUNT_KEY);
}

impl rememberOrgName(name: str) {
    try {
        if name {
            localStorage.setItem(ORG_KEY, name);
        }
    } except Exception as e {
        return;
    }
}

impl rememberAccount(who: str) {
    try {
        if who {
            localStorage.setItem(ACCOUNT_KEY, who);
        }
    } except Exception as e {
        return;
    }
}

impl forgetMe {
    ME["promise"] = None;
    ME["data"] = None;
}

impl forgetSession {
    forgetMe();
    forgetWorkspace();
    try {
        for key in SESSION_KEYS {
            localStorage.removeItem(key);
        }
    } except Exception as e {
        return;
    }
}

impl readMe -> dict[str, any] {
    try {
        name = await signedInName();
        if not name {
            forgetSession();
            await jacLogout();
            return {};
        }
        got = await (root spawn GetOrganization());
        org: OrganizationView | None = got.reports[0] if got.reports else None;
        data: dict[str, any] = {
            "profile": {"org_name": org.name if org is not None else ""},
            "identities": [{"type": "email", "value": cachedAccount() or name}],
        };
        ME["data"] = data;
        return data;
    } except Exception as e {
        return {};
    }
}

impl fetchMe -> dict[str, any] {
    if ME["data"] {
        return ME["data"];
    }
    if not jacIsLoggedIn() {
        return {};
    }
    if not ME["promise"] {
        ME["promise"] = shared(readMe());
    }
    promise: any = ME["promise"];
    held: Kept = await promise;
    if ME["promise"] == promise {
        ME["promise"] = None;
    }
    return held.value;
}

impl checkSession -> bool {
    if not jacIsLoggedIn() {
        return False;
    }
    await fetchMe();
    return jacIsLoggedIn();
}

impl fetchProfile -> dict[str, any] {
    data = await fetchMe();
    return data["profile"] if "profile" in data else {};
}

impl patchProfile(changes: dict[str, any]) -> bool {
    try {
        wanted = str(changes["org_name"] if "org_name" in changes else "");
        await (root spawn SaveOrganization(name=wanted));
        forgetMe();
        forgetWorkspace();
        if wanted {
            rememberOrgName(wanted);
        }
        return True;
    } except Exception as e {
        return False;
    }
}

impl fetchOrgName -> str {
    profile = await fetchProfile();
    name = profile["org_name"] if "org_name" in profile else "";
    return name;
}
