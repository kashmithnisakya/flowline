glob RULES: list[list[str]] = [
    ["A label is added", "Moves the task along the arrow you set", "on"],
    ["A pull request is merged", "Moves the task to Done", "on"],
    ["A reviewer requests changes", "Sends the task back to Doing", "on"],
    ["A task reaches Done", "Closes its GitHub issue", ""],
];

def:pub StepConnect -> JsxElement;
