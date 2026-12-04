impl _range(from_date: str, to_date: str) -> tuple[str, str] {
    today = now_iso()[:10];
    return (from_date or today, to_date or today);
}

impl _llm_failed(what: str, e: Exception) {
    logging.getLogger("flowline.assistant").error(
        "assistant %s failed: %s: %s. Check OPENAI_API_KEY and JAC_LLM_MODEL where the server runs "
        "and the model account's credits, then restart the server.",
        what,
        type(e).__name__,
        e,
    );
}

impl checked_proposal(proposal: ProposedAction) -> ProposedAction {
    if proposal.status and proposal.status not in STATUSES {
        proposal.status = "";
    }
    if proposal.priority and proposal.priority not in PRIORITIES {
        proposal.priority = "";
    }
    return proposal;
}

impl AskOrPropose.route with Root entry {
    said = self.message.strip();
    if not said {
        disengage;
    }
    (start, end) = _range(self.from_date, self.to_date);
    snapshot = build_snapshot(here, start, end);
    try {
        proposal: ProposedAction | None = None;
        if wants_change(said) {
            proposal = checked_proposal(propose_action(said, snapshot));
        }
        if proposal is not None and proposal.kind in ["create_task", "move_task"] {
            report AssistantReply(kind="change", proposal=proposal);
        } else {
            report AssistantReply(kind="answer", text=answer_question(said, snapshot));
        }
    } except Exception as e {
        _llm_failed("message", e);
    }
}

impl AskAssistant.ask with Root entry {
    if not self.question.strip() {
        disengage;
    }
    (start, end) = _range(self.from_date, self.to_date);
    snapshot = build_snapshot(here, start, end);
    try {
        report answer_question(self.question.strip(), snapshot);
    } except Exception as e {
        _llm_failed("answer", e);
    }
}

impl WriteStandup.compose with Root entry {
    (start, end) = _range(self.from_date, self.to_date);
    snapshot = build_snapshot(here, start, end);
    try {
        report write_standup(snapshot, self.period);
    } except Exception as e {
        _llm_failed("standup note", e);
    }
}

impl ProposeAction.suggest with Root entry {
    if not self.instruction.strip() {
        disengage;
    }
    (start, end) = _range(self.from_date, self.to_date);
    snapshot = build_snapshot(here, start, end);
    try {
        proposal = propose_action(self.instruction.strip(), snapshot);
    } except Exception as e {
        _llm_failed("proposal", e);
        disengage;
    }
    report checked_proposal(proposal);
}
