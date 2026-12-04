import from "sonner" { toast }

def:pub ChecklistEditor(
    taskId: str, items: list[dict[str, any]], onChange: Callable[[TaskView], any] = None
) -> JsxElement;
