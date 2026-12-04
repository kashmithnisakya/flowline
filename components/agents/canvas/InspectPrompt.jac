glob VARS: list[str] = ["{task.title}", "{task.notes}", "{pr.diff}", "{step.name}"];

def:pub InspectPrompt(text: str, model: str, onText: Callable[[str], any]) -> JsxElement;
