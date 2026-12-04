glob HOW_TO: list[str] = [
    "Drag a step to move it. Drag empty canvas to pan.",
    "Drag from a step's edge (the dots) to another step to connect them.",
    "Click an arrow to label it, or a step to rename it, change its kind or remove it.",
];

def:pub EditGuide(issues: list[str]) -> JsxElement;
