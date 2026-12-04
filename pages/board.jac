import from "sonner" { toast }
import from "react" { useEffect }

glob BLANK_TASK: dict[str, str] = {
         "title": "",
         "category": "",
         "estimate": "",
         "tags": "",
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
     BLANK_MOVE: dict[str, str] = {"reviewer": "none", "review_due": "", "pr": "", "note": ""},
     HANDOFF_KINDS: list[str] = ["handoff", "blocked"],
     FORM_KEYS: list[str] = [
         "title",
         "category",
         "estimate",
         "tags",
         "project",
         "priority",
         "status",
         "due_date",
         "start_date",
         "notes",
         "issue",
         "pr",
         "reviewer",
         "review_due",
     ],
     NO_SWITCH: dict[str, str] = {"kind": "", "id": "", "key": "", "title": ""};

glob SYNC_ROUNDS: int = 40,
     POLL_MS: int = 60000,
     DRAIN_MS: int = 20000,
     SAVE_FILTERS_MS: int = 800;

def:pub page -> JsxPage;
