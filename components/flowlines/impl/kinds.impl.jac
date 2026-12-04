impl colorKey(raw: str) -> str {
    if raw in DOT_FILL {
        return raw;
    }
    return "slate";
}

impl triggerNote(trigger: str, wanted: str) -> str {
    if trigger == "label" {
        return "moves when labelled " + wanted;
    }
    if trigger == "pr_merged" {
        return "moves when the PR merges";
    }
    if trigger == "changes_requested" {
        return "moves when a review requests changes";
    }
    return "";
}

impl ownerWord(owner: str) -> str {
    who = owner.strip() if owner else "";
    if who == "anyone" {
        return "Anyone";
    }
    return who or "No one yet";
}

impl ruleWords(step: StepView) -> str {
    if step.needs_due_date and step.needs_pr {
        return "needs a due date and a PR";
    }
    if step.needs_due_date {
        return "needs a due date";
    }
    return "needs a PR" if step.needs_pr else "";
}

impl nodeCount(step: StepView) -> str {
    n = step.task_count;
    said = (
        str(n) + " in the last 7 days"
            if step.kind == "done"
            else str(n) + (" task" if n == 1 else " tasks")
    );
    rules = ruleWords(step);
    return said + ", " + rules if rules else said;
}

impl moveRefusal(steps: list[StepView], stepId: str, fromStep: str, due: str, pr: str) -> str {
    if not stepId or stepId == fromStep {
        return "";
    }
    for s in steps {
        if s.id != stepId {
            continue;
        }
        if s.needs_due_date and not due {
            return s.name + " needs a due date";
        }
        if s.needs_pr and not pr.strip() {
            return s.name + " needs a linked PR";
        }
    }
    return "";
}
