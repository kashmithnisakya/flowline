glob DOTS: list[str] = [
    "bg-project-1",
    "bg-project-2",
    "bg-project-3",
    "bg-project-4",
    "bg-project-5",
    "bg-project-6",
    "bg-project-7",
    "bg-project-8",
];
def:pub projectDot(i: int) -> str;

def:pub ProjectDot(i: int = 0, className: str = "") -> JsxElement;
