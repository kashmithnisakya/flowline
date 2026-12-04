import from "sonner" { toast }
import from "react" { useEffect, useLayoutEffect }

glob BLANK_STEP: dict[str, str] = {"name": "", "kind": "active", "color": "indigo", "blurb": ""},
     BLANK_TASK: dict[str, str] = {
         "title": "",
         "category": "",
         "tags": "",
         "estimate": "",
         "project": "",
         "priority": "Medium",
         "status": "Backlog",
         "due_date": "",
         "start_date": "",
         "notes": "",
         "issue": "",
         "pr": "",
         "reviewer": "none",
         "review_due": "",
     },
     HANDOFF_KINDS: list[str] = ["handoff", "blocked"],
     KIND_ORDER: list[str] = ["start", "active", "handoff", "blocked", "done"],
     PANEL_W: float = 440.0,
     PAN_MARGIN: float = 24.0;

def:pub page -> JsxPage;
