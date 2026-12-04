import from "@jac/runtime" { navigate, useLocation }
import from "sonner" { toast }
import from "react" { useEffect }

glob QUICK_ASKS: list[dict[str, str]] = [
         {"label": "Today's standup", "kind": "note", "value": "today"},
         {"label": "This week", "kind": "note", "value": "this week"},
         {
             "label": "What's blocked?",
             "kind": "ask",
             "value": "What is blocked right now, and why?",
         },
         {
             "label": "Needs chasing",
             "kind": "ask",
             "value": "What is overdue, stale, or has been waiting in review too long?",
         },
     ],
     MIN_CITE: int = 6,
     MAX_CITES: int = 5;
def isoDaysAgo(back: int) -> str;
def announceRefresh;
def noteSection(title: str, items: any) -> list[str];
def citeOrder(d: dict[str, any]) -> int;
def citeLength(t: any) -> int;
def isWordChar(ch: str) -> bool;
def findTitle(hay: str, needle: str, taken: list[dict[str, int]]) -> int;

def:pub AssistantDock(
    open: bool = False,
    onOpenChange: Callable[[bool], any] = None,
    docked: bool = False,
    narrow: bool = False,
) -> JsxElement;
def Citations(cites: list[dict[str, str]], onOpen: Callable[[any, str], any]) -> JsxElement;
def NoteList(title: str, items: list[str]) -> JsxElement;
def ProposalCard(
    proposal: any, state: str, busy: bool, onApply: Callable[[], any], onDismiss: Callable[[], any]
) -> JsxElement;
