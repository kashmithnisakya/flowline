glob VARS: list[str] = ["{task.title}", "{task.notes}", "{pr.diff}", "{step.name}"];

def:pub StepPrompt(draft: dict[str, any], onField: Callable[[str, any], any]) -> JsxElement;
