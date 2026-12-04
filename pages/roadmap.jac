import from "sonner" { toast }
import from "react" { useEffect }

glob WEEKS: int = 12,
     LEAD_WEEKS: int = 2,
     STEP_WEEKS: int = 4,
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
     HANDOFF_KINDS: list[str] = ["handoff", "blocked"];

def:pub page -> JsxPage;
