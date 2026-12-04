import from "react" { useEffect }

glob THEME_CHOICES: list[list[str]] = [["light", "Light"], ["dark", "Dark"], ["system", "System"]];

def:pub PreferencesSection -> JsxElement;
