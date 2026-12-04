glob SWATCH_FILL: dict[str, str] = {
    "sky": "bg-step-sky",
    "indigo": "bg-step-indigo",
    "amber": "bg-step-amber",
    "rose": "bg-step-rose",
    "emerald": "bg-step-emerald",
    "slate": "bg-step-slate",
};

def:pub StepName(name: str, color: str = "slate", className: str = "") -> JsxElement;
