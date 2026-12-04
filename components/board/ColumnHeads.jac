import from "react" { useEffect }

glob LABELS: list[str] = ["Task", "People", "Due", "GitHub", "AI"];

def:pub ColumnHeads -> JsxElement;
