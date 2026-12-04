import logging;

obj StandupNote {
    has headline: str,
        shipped: list[str],
        in_flight: list[str],
        blocked: list[str],
        needs_attention: list[str];
}

obj ProposedAction {
    has kind: str,
        title: str,
        project: str,
        assignee: str,
        status: str,
        priority: str,
        category: str,
        due_date: str,
        note: str,
        confidence: str;
}

obj AssistantReply {
    has kind: str,
        text: str = "",
        proposal: ProposedAction | None = None;
}

glob ASSISTANT_RULES: str = "You are the assistant inside Flowline, a kanban and daily-log tool "
         "for small teams. Answer ONLY from the workspace snapshot you are given. Never invent "
         "tasks, people, projects or dates: if the snapshot does not contain the answer, say so "
         "plainly. Team members do not have accounts, so always write about them in the third "
         "person. Be terse and concrete.",
     ANSWER_RETRIES: int = 3;

def answer_question(question: str, workspace: Snapshot) -> str by llm(
    system_prompt=ASSISTANT_RULES, max_output_retries=ANSWER_RETRIES
);

def write_standup(workspace: Snapshot, period: str) -> StandupNote by llm(
    system_prompt=ASSISTANT_RULES, max_output_retries=ANSWER_RETRIES
);

def propose_action(instruction: str, workspace: Snapshot) -> ProposedAction by llm(
    system_prompt=ASSISTANT_RULES, max_output_retries=ANSWER_RETRIES
);

def wants_change(message: str) -> bool by llm(
    system_prompt=ASSISTANT_RULES, max_output_retries=ANSWER_RETRIES
);

sem answer_question = "Answer the user's question about their standup workspace using only\n"
    "the snapshot. Prefer concrete names, counts and dates over generalities. If the snapshot "
    "does\n"
    "not contain the answer, say that plainly instead of guessing. Two or three sentences unless "
    "the\n"
    "question demands a list.";

sem answer_question.question = "The user's question, in their own words.";
sem answer_question.workspace = "The current workspace: tasks, people, projects and recent "
    "activity.";

sem write_standup = "Write the standup note a team lead would post. Ground every line in the\n"
    "snapshot: name the people and tasks. Say nothing about work that is not present. Leave a "
    "list\n"
    "empty rather than padding it.";

sem write_standup.workspace = "The current workspace: tasks, people, projects and recent activity.";
sem write_standup.period = "The period the note covers, e.g. 'today' or 'this week'.";

sem StandupNote = "A standup note, ready to paste into a team channel.";
sem StandupNote.headline = "One sentence on where the team stands overall.";
sem StandupNote.shipped = "Work completed in the period. One short line each, naming the person.";
sem StandupNote.in_flight = "Work actively moving. One short line each, naming the person.";
sem StandupNote.blocked = "Blocked work, with the reason from the snapshot. One line each.";
sem StandupNote.needs_attention = "Anything a lead should chase: overdue, stale, or waiting in "
    "review too long.";

sem propose_action = "Turn the user's request into ONE proposed change to the board. Do not\n"
    "invent a project or person that is absent from the snapshot: leave the field empty instead. "
    "This\n"
    "is only a proposal, a human confirms it before anything is written.";

sem propose_action.instruction = "What the user asked for, in their own words.";
sem propose_action.workspace = "The current workspace, for resolving names of people and projects.";

sem wants_change = "Decide what the user wants. True when they are asking to change the board:\n"
    "add a task, or move one to another step. False when they are asking a question about the\n"
    "workspace, even a question about what should change.";

sem wants_change.message = "What the user typed, in their own words.";

sem ProposedAction = "A single proposed board change, awaiting human confirmation.";
sem ProposedAction.kind = "Either 'create_task' or 'move_task'. Use 'none' if the request is not a "
    "board change.";
sem ProposedAction.title = "The task title. For a move, the title of the existing task being moved.";
sem ProposedAction.project = "Project name, exactly as it appears in the snapshot, or empty.";
sem ProposedAction.assignee = "Member name, exactly as it appears in the snapshot, or empty.";
sem ProposedAction.status = "One of the board columns, or empty to leave it in Backlog.";
sem ProposedAction.priority = "High, Medium or Low. Empty means Medium.";
sem ProposedAction.category = "A category from the workspace vocabulary, or empty.";
sem ProposedAction.due_date = "ISO date (YYYY-MM-DD) or empty. Never guess a date.";
sem ProposedAction.note = "One sentence telling the user what this will do and what you assumed.";
sem ProposedAction.confidence = "high, medium or low: how sure you are this is what the user meant.";

def _range(from_date: str, to_date: str) -> tuple[str, str];
def _llm_failed(what: str, e: Exception);
def checked_proposal(proposal: ProposedAction) -> ProposedAction;

walker:prot AskOrPropose {
    has message: str = "",
        from_date: str = "",
        to_date: str = "",
        reports: list[AssistantReply] = [];

    can route with Root entry;
}

walker:prot AskAssistant {
    has question: str = "",
        from_date: str = "",
        to_date: str = "",
        reports: list[str] = [];

    can ask with Root entry;
}

walker:prot WriteStandup {
    has period: str = "today",
        from_date: str = "",
        to_date: str = "",
        reports: list[StandupNote] = [];

    can compose with Root entry;
}

walker:prot ProposeAction {
    has instruction: str = "",
        from_date: str = "",
        to_date: str = "",
        reports: list[ProposedAction] = [];

    can suggest with Root entry;
}
