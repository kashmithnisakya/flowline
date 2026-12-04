# Checklist

The task dialog's checklist: add, check, rename and remove, each written at
once through its own walker rather than on Save, so a dialog save can never
clobber it. Mount it keyed by task id; `onChange` gets the task view each
write reports, so the page can refresh its card.

## ChecklistEditor

Every write reports the task view; take its checklist and pass it up.

Enter and the blur that follows both land here; only the first renames.
