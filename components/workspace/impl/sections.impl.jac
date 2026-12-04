impl askedSection(path: str, search: str) -> str {
    w: any = window;
    params: any = new(w.URLSearchParams, search);
    wanted = str(params.get("tab") or "");
    for item in SECTIONS {
        if item[0] == wanted {
            return wanted;
        }
    }
    if path == "/github" or params.get("view") {
        return "github";
    }
    return "";
}

impl currentFromAddress -> str {
    w: any = window;
    return askedSection(str(w.location.pathname), str(w.location.search)) or SECTIONS[0][0];
}
