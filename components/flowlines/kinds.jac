glob:pub KIND_LABEL: dict[str, str] = {
             "start": "Start",
             "active": "Active",
             "handoff": "Handoff",
             "blocked": "Blocked",
             "done": "Done",
         },
         KIND_HINT: dict[str, str] = {
             "start": "where new work lands",
             "active": "someone is working on it",
             "handoff": "waiting on someone else",
             "blocked": "stuck, needs attention",
             "done": "finished, work stops here",
         },
         KIND_TONE: dict[str, str] = {
             "start": "text-subtle",
             "active": "text-subtle",
             "handoff": "text-subtle",
             "blocked": "text-destructive",
             "done": "text-subtle",
         },
         COLOR_KEYS: list[str] = ["sky", "indigo", "amber", "rose", "emerald", "slate"],
         DOT_FILL: dict[str, str] = {
             "sky": "bg-step-sky",
             "indigo": "bg-step-indigo",
             "amber": "bg-step-amber",
             "rose": "bg-step-rose",
             "emerald": "bg-step-emerald",
             "slate": "bg-step-slate",
         },
         TEXT_FILL: dict[str, str] = {
             "sky": "text-step-sky-ink",
             "indigo": "text-step-indigo-ink",
             "amber": "text-step-amber-ink",
             "rose": "text-step-rose-ink",
             "emerald": "text-step-emerald-ink",
             "slate": "text-step-slate-ink",
         },
         CARD_TINT: dict[str, str] = {
             "sky": "border-border bg-card",
             "indigo": "border-border bg-card",
             "amber": "border-border bg-card",
             "rose": "border-border bg-card",
             "emerald": "border-border bg-card",
             "slate": "border-border bg-card",
         };

glob:pub DOT_VAR: dict[str, str] = {
    "sky": "var(--step-sky)",
    "indigo": "var(--step-indigo)",
    "amber": "var(--step-amber)",
    "rose": "var(--step-rose)",
    "emerald": "var(--step-emerald)",
    "slate": "var(--step-slate)",
};

glob CARD_BAR: dict[str, str] = {
         "sky": "",
         "indigo": "",
         "amber": "",
         "rose": "",
         "emerald": "",
         "slate": "",
     },
     LANE_BAR: dict[str, str] = {
         "sky": "bg-step-sky",
         "indigo": "bg-step-indigo",
         "amber": "bg-step-amber",
         "rose": "bg-step-rose",
         "emerald": "bg-step-emerald",
         "slate": "bg-step-slate",
     },
     RING_TINT: dict[str, str] = {
         "sky": "ring-2 ring-step-sky/60",
         "indigo": "ring-2 ring-step-indigo/60",
         "amber": "ring-2 ring-step-amber/60",
         "rose": "ring-2 ring-step-rose/60",
         "emerald": "ring-2 ring-step-emerald/60",
         "slate": "ring-2 ring-step-slate/60",
     },
     COUNT_TINT: dict[str, str] = {
         "sky": "border-transparent bg-muted text-muted-foreground",
         "indigo": "border-transparent bg-muted text-muted-foreground",
         "amber": "border-transparent bg-muted text-muted-foreground",
         "rose": "border-transparent bg-muted text-muted-foreground",
         "emerald": "border-transparent bg-muted text-muted-foreground",
         "slate": "border-transparent bg-muted text-muted-foreground",
     };
def:pub colorKey(raw: str) -> str;

glob:pub CARRY_LABEL: dict[str, str] = {"issue": "Issue", "pr": "PR"},
         TRIGGER_PICKS: list[dict[str, str]] = [
             {"key": "", "text": "Never"},
             {"key": "label", "text": "A label is added"},
             {"key": "pr_merged", "text": "PR merged"},
             {"key": "changes_requested", "text": "Changes requested"},
         ];
def:pub triggerNote(trigger: str, wanted: str) -> str;
def:pub ownerWord(owner: str) -> str;
def:pub ruleWords(step: StepView) -> str;
def:pub nodeCount(step: StepView) -> str;
def:pub moveRefusal(steps: list[StepView], stepId: str, fromStep: str, due: str, pr: str) -> str;
