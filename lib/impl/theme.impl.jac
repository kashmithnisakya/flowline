impl getThemePref -> str {
    saved = localStorage.getItem(THEME_KEY) or "";
    return saved if saved in THEME_PREFS else "system";
}

impl applyTheme(pref: str) {
    dark = pref == "dark";
    win: any = window;
    doc: any = document;
    if pref == "system" {
        media: any = win.matchMedia("(prefers-color-scheme: dark)");
        dark = bool(media.matches);
    }
    docRoot: any = doc.documentElement;
    if dark {
        docRoot.classList.add("dark");
    } else {
        docRoot.classList.remove("dark");
    }
    docRoot.style.colorScheme = "dark" if dark else "light";
    docRoot.style.backgroundColor = GROUND_DARK if dark else GROUND_LIGHT;
    meta: any = doc.querySelector("meta[name=theme-color]");
    if meta {
        meta.setAttribute("content", GROUND_DARK if dark else GROUND_LIGHT);
    }
    win.dispatchEvent(new(win.CustomEvent, "flowline:theme", {"detail": pref}));
}

impl setThemePref(pref: str) {
    localStorage.setItem(THEME_KEY, pref);
    applyTheme(pref);
}

impl isDarkNow -> bool {
    doc: any = document;
    return bool(doc.documentElement.classList.contains("dark"));
}

impl watchTheme {
    win: any = window;
    media: any = win.matchMedia("(prefers-color-scheme: dark)");
    media.addEventListener(
        "change",
        lambda {
            if getThemePref() == "system" {
                applyTheme("system");
            }
        },
    );
    win.addEventListener(
        "storage",
        lambda (e: any) {
            if e.key == THEME_KEY {
                applyTheme(getThemePref());
            }
        },
    );
}
