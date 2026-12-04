glob THEME_KEY: str = "flowline-theme",
     THEME_PREFS: list[str] = ["light", "dark", "system"],
     GROUND_LIGHT: str = "#FAFAF8",
     GROUND_DARK: str = "#111413";

glob:pub THEME_CHOICES: list[list[str]] = [
    ["light", "Light"],
    ["dark", "Dark"],
    ["system", "System"],
];

with entry {
    applyTheme(getThemePref());
}

def:pub getThemePref -> str;
def:pub applyTheme(pref: str);

def:pub setThemePref(pref: str);
def:pub isDarkNow -> bool;
def:pub watchTheme;
