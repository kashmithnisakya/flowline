glob ICON: dict[str, str] = {
    "sky": "text-step-sky",
    "indigo": "text-step-indigo",
    "amber": "text-step-amber",
    "rose": "text-step-rose",
    "emerald": "text-step-emerald",
    "slate": "text-step-slate",
};

def key(color: str) -> str;
def:pub stepIcon(color: str) -> str;
def:pub StepIcon(color: str = "slate", kind: str = "start", size: int = 14) -> JsxElement;

def:pub StepBadge(name: str, color: str = "slate", kind: str = "", size: str = "md") -> JsxElement;
