import from "@jac/runtime" { navigate, useLocation }
import from "react" { useEffect }

glob:pub NAV_PAGES: list[dict[str, str]] = [
    {
        "key": "overview",
        "label": "Overview",
        "to": "/overview",
        "group": "home",
        "keywords": "insights charts progress blocked overdue report",
    },
    {
        "key": "ai",
        "label": "AI",
        "to": "/ai",
        "group": "home",
        "keywords": "code review responsibilities runs agents model",
    },
    {
        "key": "board",
        "label": "Board",
        "to": "/board",
        "group": "project",
        "keywords": "tasks steps cards list",
    },
    {
        "key": "flowline",
        "label": "Flow line",
        "to": "/flowlines",
        "group": "project",
        "keywords": "workflow steps process transitions design",
    },
    {
        "key": "roadmap",
        "label": "Roadmap",
        "to": "/roadmap",
        "group": "project",
        "keywords": "timeline schedule plan dates",
    },
    {
        "key": "workspace",
        "label": "Workspace",
        "to": "/workspace",
        "group": "setup",
        "keywords": "organization people members roster roles projects team",
    },
];

glob WORKSPACE_TABS: list[dict[str, str]] = [
         {
             "key": "github",
             "label": "GitHub",
             "to": "/workspace?tab=github",
             "group": "setup",
             "keywords": "issues pull requests repositories sync",
         },
         {
             "key": "preferences",
             "label": "Preferences",
             "to": "/workspace?tab=preferences",
             "group": "setup",
             "keywords": "settings theme dark light appearance",
         },
     ],
     ACTIONS: list[dict[str, str]] = [
         {"key": "new-task", "label": "New task", "keywords": "create add card"},
         {
             "key": "ask",
             "label": "Ask about this workspace",
             "keywords": "assistant question standup note help",
         },
         {"key": "theme", "label": "Switch theme", "keywords": "dark light mode appearance"},
         {"key": "signout", "label": "Sign out", "keywords": "log out logout"},
     ],
     RECENT_KEY: str = "flowline-recent-tasks",
     ASK_PICKED: int = -2,
     MAX_TASKS: int = 8,
     MAX_RECENT: int = 5;
def matches(label: str, keywords: str, q: str) -> bool;
def:pub modKey -> str;
def readRecent -> list[dict[str, str]];

def rememberTask(id: str, title: str, project: str);
def:pub PageIcon(name: str, size: int = 16, className: str = "") -> JsxElement;

def:pub CommandPalette(
    open: bool, onOpenChange: Callable[[bool], any], canAsk: bool = True
) -> JsxElement;
