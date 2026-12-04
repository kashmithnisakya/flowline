import from "sonner" { toast }

def:pub AiSwitch(
    enabled: bool, enabledAt: str, loading: bool, onChanged: Callable[[], any]
) -> JsxElement;
