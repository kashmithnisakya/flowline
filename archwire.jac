graph layers {
    layer all { *; }
}

graph spaces {
    space api: native { models | services.* | review.*; }
    space site: browser { entry main; pages.* | components.* | lib.*; }

    app flowline { run api; serve site; }
}

graph import {
    components.agents.AgentSteps ++> components.agents.AgentDialog { AgentSteps }
    components.common.AiMark ++> components.agents.AgentDialog { AiMark }
    components.common.glyphs ++> components.agents.AgentDialog { Spinner }
    components.ui.button ++> components.agents.AgentDialog { Button }
    components.ui.dialog ++> components.agents.AgentDialog {
        Dialog,
        DialogContent,
        DialogHeader,
        DialogTitle,
        DialogDescription,
        DialogFooter,
    }
    models ++> components.agents.AgentDialog { RoleView, StepView, Project }
    components.common.AiMark ++> components.agents.AgentRow { AiMark }
    components.ui.button ++> components.agents.AgentRow { Button }
    components.ui.switch ++> components.agents.AgentRow { Switch }
    lib.agents ++> components.agents.AgentRow { statusOf, whenText, modelLabel }
    models ++> components.agents.AgentRow { AgentView, StepView }
    components.agents.StepModel ++> components.agents.AgentSteps { StepModel }
    components.agents.StepPrompt ++> components.agents.AgentSteps { StepPrompt }
    components.agents.StepRole ++> components.agents.AgentSteps { StepRole }
    components.agents.StepTools ++> components.agents.AgentSteps { StepTools }
    components.agents.StepWhen ++> components.agents.AgentSteps { StepWhen }
    models ++> components.agents.AgentSteps { RoleView, StepView, Project }
    components.agents.AgentRow ++> components.agents.AgentTable { AgentRow }
    components.agents.DeleteAgentDialog ++> components.agents.AgentTable { DeleteAgentDialog }
    components.ui.button ++> components.agents.AgentTable { Button }
    components.ui.skeleton ++> components.agents.AgentTable { Skeleton }
    lib.run ++> components.agents.AgentTable { launch }
    models ++> components.agents.AgentTable { AgentView, RoleView, StepView }
    components.agents.AgentDialog ++> components.agents.AgentsPanel { AgentDialog }
    components.agents.AgentTable ++> components.agents.AgentsPanel { AgentTable }
    components.ui.button ++> components.agents.AgentsPanel { Button }
    lib.agents ++> components.agents.AgentsPanel {
        blankAgent,
        draftOf,
        applyDuties,
        withAccess,
        seedFor,
        agentOf,
    }
    lib.run ++> components.agents.AgentsPanel { launch }
    lib.workspace ++> components.agents.AgentsPanel { loadWorkspace, forgetWorkspace }
    models ++> components.agents.AgentsPanel { AgentView, RoleView, StepView, Project }
    services.agents.crew ++> components.agents.AgentsPanel {
        ListAgents,
        SaveAgent,
        SetAgentEnabled,
        DeleteAgent,
    }
    services.agents.keys ++> components.agents.AgentsPanel { ListAiKeys }
    components.ui.input ++> components.agents.CustomFields { Input }
    components.ui.label ++> components.agents.CustomFields { Label }
    components.workspace.ConfirmDialog ++> components.agents.DeleteAgentDialog { ConfirmDialog }
    lib.run ++> components.agents.DeleteAgentDialog { launch }
    models ++> components.agents.DeleteAgentDialog { AgentView }
    components.common.glyphs ++> components.agents.KeyField { Spinner }
    components.ui.button ++> components.agents.KeyField { Button }
    components.ui.input ++> components.agents.KeyField { Input }
    components.ui.label ++> components.agents.KeyField { Label }
    lib.run ++> components.agents.KeyField { launch }
    components.agents.LimitsCard ++> components.agents.KeysPanel { LimitsCard }
    components.agents.ProviderCard ++> components.agents.KeysPanel { ProviderCard }
    components.ui.skeleton ++> components.agents.KeysPanel { Skeleton }
    lib.workspace ++> components.agents.KeysPanel { forgetWorkspace }
    models ++> components.agents.KeysPanel { AiKeys }
    services.agents.keys ++> components.agents.KeysPanel {
        ListAiKeys,
        SaveProviderKey,
        RemoveProviderKey,
        TestProvider,
        SaveAiLimits,
    }
    components.ui.button ++> components.agents.LimitsCard { Button }
    components.ui.input ++> components.agents.LimitsCard { Input }
    components.ui.label ++> components.agents.LimitsCard { Label }
    components.workspace.icons ++> components.agents.PickChip { IconCheck }
    components.agents.CustomFields ++> components.agents.ProviderCard { CustomFields }
    components.agents.KeyField ++> components.agents.ProviderCard { KeyField }
    components.ui.button ++> components.agents.ProviderCard { Button }
    models ++> components.agents.ProviderCard { ProviderView }
    components.ui.button ++> components.agents.StepModel { Button }
    components.ui.label ++> components.agents.StepModel { Label }
    components.ui.label ++> components.agents.StepPrompt { Label }
    components.ui.textarea ++> components.agents.StepPrompt { Textarea }
    constants ++> components.agents.StepPrompt { AGENT_SETUP }
    components.ui.button ++> components.agents.StepRole { Button }
    components.ui.input ++> components.agents.StepRole { Input }
    components.ui.label ++> components.agents.StepRole { Label }
    models ++> components.agents.StepRole { RoleView }
    components.agents.PickChip ++> components.agents.StepTools { PickChip }
    components.ui.label ++> components.agents.StepTools { Label }
    constants ++> components.agents.StepTools { AGENT_TOOLS, AGENT_DUTIES }
    lib.agents ++> components.agents.StepTools { covers }
    components.agents.PickChip ++> components.agents.StepWhen { PickChip }
    components.ui.label ++> components.agents.StepWhen { Label }
    constants ++> components.agents.StepWhen { AGENT_EVENTS }
    models ++> components.agents.StepWhen { StepView, Project }
    components.agents.canvas.CanvasEdges ++> components.agents.canvas.AgentCanvas { CanvasEdges }
    components.agents.canvas.CanvasNode ++> components.agents.canvas.AgentCanvas { CanvasNode }
    lib.agents ++> components.agents.canvas.AgentCanvas { toolKind }
    lib.canvas ++> components.agents.canvas.AgentCanvas { CANVAS_W, CANVAS_H, nodeTitle, nodeText }
    models ++> components.agents.canvas.AgentCanvas { AgentView, StepView, RoleView }
    lib.canvas ++> components.agents.canvas.CanvasEdges { findNode, edgePath }
    components.agents.canvas.NodeHeader ++> components.agents.canvas.CanvasNode { NodeHeader }
    components.agents.canvas.NodePort ++> components.agents.canvas.CanvasNode { NodePort }
    lib.canvas ++> components.agents.canvas.CanvasPalette { NODE_TYPES }
    components.ui.input ++> components.agents.canvas.InspectOther { Input }
    components.ui.label ++> components.agents.canvas.InspectOther { Label }
    models ++> components.agents.canvas.InspectOther { RoleView }
    components.ui.label ++> components.agents.canvas.InspectPrompt { Label }
    components.ui.textarea ++> components.agents.canvas.InspectPrompt { Textarea }
    constants ++> components.agents.canvas.InspectPrompt { AGENT_SETUP }
    components.ui.label ++> components.agents.canvas.InspectTool { Label }
    constants ++> components.agents.canvas.InspectTool { AGENT_TOOLS }
    lib.agents ++> components.agents.canvas.InspectTool { toolKind, covers }
    components.agents.PickChip ++> components.agents.canvas.InspectTrigger { PickChip }
    components.ui.label ++> components.agents.canvas.InspectTrigger { Label }
    constants ++> components.agents.canvas.InspectTrigger { AGENT_EVENTS }
    models ++> components.agents.canvas.InspectTrigger { StepView }
    components.common.AiMark ++> components.agents.canvas.NodeHeader { AiMark }
    lib.canvas ++> components.agents.canvas.NodeHeader { NODE_W, NODE_H, CANVAS_W, CANVAS_H }
    lib.run ++> components.agents.canvas.NodeHeader { launch }
    components.agents.canvas.InspectOther ++> components.agents.canvas.NodeInspector {
        InspectOther,
    }
    components.agents.canvas.InspectPrompt ++> components.agents.canvas.NodeInspector {
        InspectPrompt,
    }
    components.agents.canvas.InspectTool ++> components.agents.canvas.NodeInspector { InspectTool }
    components.agents.canvas.InspectTrigger ++> components.agents.canvas.NodeInspector {
        InspectTrigger,
    }
    components.ui.button ++> components.agents.canvas.NodeInspector { Button }
    lib.canvas ++> components.agents.canvas.NodeInspector { nodeTitle }
    models ++> components.agents.canvas.NodeInspector { AgentView, StepView, RoleView }
    lib.run ++> components.agents.canvas.NodePort { launch }
    constants ++> components.ai.AiStatus { AGENT_LIMITS }
    services.agents.agents ++> components.ai.AiStatus { CheckReviewService }
    components.ai.ConsentDialog ++> components.ai.AiSwitch { ConsentDialog }
    components.ui.skeleton ++> components.ai.AiSwitch { Skeleton }
    components.ui.switch ++> components.ai.AiSwitch { Switch }
    lib.dates ++> components.ai.AiSwitch { prettyDay }
    lib.run ++> components.ai.AiSwitch { launch }
    services.agents.agents ++> components.ai.AiSwitch { SetAiEnabled }
    components.ai.WhatIsSent ++> components.ai.ConsentDialog { WhatIsSent }
    components.common.AiMark ++> components.ai.ConsentDialog { AiMark }
    components.ui.button ++> components.ai.ConsentDialog { Button }
    components.ui.dialog ++> components.ai.ConsentDialog {
        Dialog,
        DialogContent,
        DialogHeader,
        DialogTitle,
        DialogDescription,
        DialogFooter,
    }
    components.workspace.roles.Responsibilities ++> components.ai.RolePanel { Responsibilities }
    models ++> components.ai.RolePanel { RoleView, StepView, ResponsibilityView }
    components.board.AgentRunRow ++> components.ai.RunLine { runStatus, runLine }
    components.common.AiMark ++> components.ai.RunLine { AiMark }
    components.common.CommandPalette ++> components.ai.RunLine { PageIcon }
    components.ui.button ++> components.ai.RunLine { Button }
    lib.dates ++> components.ai.RunLine { prettyDay }
    models ++> components.ai.RunLine { AgentRunLine }
    components.ai.RunLine ++> components.ai.RunList { RunLine }
    components.ui.button ++> components.ai.RunList { Button }
    components.ui.skeleton ++> components.ai.RunList { Skeleton }
    models ++> components.ai.RunList { AgentRunLine }
    components.common.AiMark ++> components.assistant.AssistantDock { AiMark }
    components.common.Markdown ++> components.assistant.AssistantDock { Markdown }
    components.common.glyphs ++> components.assistant.AssistantDock { WarnIcon }
    components.ui.button ++> components.assistant.AssistantDock { Button }
    components.ui.sheet ++> components.assistant.AssistantDock { Sheet, SheetContent, SheetTitle }
    lib.dates ++> components.assistant.AssistantDock { prettyDay }
    lib.proposal ++> components.assistant.AssistantDock { showProposal, clearProposal }
    lib.run ++> components.assistant.AssistantDock { launch }
    lib.voice ++> components.assistant.AssistantDock { hasVoice, startVoice, stopVoice }
    models ++> components.assistant.AssistantDock { TaskPage, TaskTitle }
    services.assistant.assistant ++> components.assistant.AssistantDock {
        AskAssistant,
        AskOrPropose,
        WriteStandup,
    }
    services.projects.projects ++> components.assistant.AssistantDock { ListProjects }
    services.roster.roster ++> components.assistant.AssistantDock { ListMembers }
    services.tasks.tasks ++> components.assistant.AssistantDock {
        ListTasks,
        ListTaskTitles,
        CreateTask,
        MoveTask,
    }
    components.auth.AuthGlyphs ++> components.auth.PasswordField { EyeGlyph, RuleGlyph }
    components.ui.input ++> components.auth.PasswordField { Input }
    components.ui.label ++> components.auth.PasswordField { Label }
    components.common.glyphs ++> components.auth.SsoButtons { Spinner }
    lib.auth ++> components.auth.SsoButtons { ssoWays, ssoStart }
    lib.run ++> components.auth.SsoButtons { launch, shared, Kept }
    components.common.AiMark ++> components.board.AgentRunRow { AiMark }
    components.ui.button ++> components.board.AgentRunRow { Button }
    constants ++> components.board.AgentRunRow { AGENT_LIMITS }
    models ++> components.board.AgentRunRow { AgentRunView }
    components.board.AgentRunRow ++> components.board.AgentRuns { AgentRunRow }
    constants ++> components.board.AgentRuns { AI_RESPONSIBILITIES }
    lib.run ++> components.board.AgentRuns { launch }
    models ++> components.board.AgentRuns { AgentRunView }
    services.agents.agents ++> components.board.AgentRuns { ListRuns, RetryRun, CancelRun }
    components.common.AiMark ++> components.board.AiChip { AiMark }
    models ++> components.board.AiChip { TaskRow }
    components.common.glyphs ++> components.board.BoardActions { Spinner }
    components.ui.button ++> components.board.BoardActions { Button }
    lib.run ++> components.board.BoardSearch { launch }
    components.ui.skeleton ++> components.board.BoardSkeleton { Skeleton }
    lib.session ++> components.board.BoardSkeleton { STEPS_KEY }
    components.ui.checkbox ++> components.board.Checklist { Checkbox }
    components.ui.input ++> components.board.Checklist { Input }
    lib.run ++> components.board.Checklist { launch }
    models ++> components.board.Checklist { TaskView }
    services.tasks.tasks ++> components.board.Checklist {
        AddChecklistItem,
        SetChecklistItem,
        RemoveChecklistItem,
    }
    components.board.ColumnGuide ++> components.board.ColumnHandle { ColumnGuide }
    lib.run ++> components.board.ColumnHandle { launch }
    components.board.ColumnHandle ++> components.board.ColumnHeads { ColumnHandle }
    components.board.TaskCells ++> components.board.ColumnHeads { GROUP_COLUMNS }
    components.board.columnWidths ++> components.board.ColumnHeads {
        clampWidth,
        fitWidth,
        headWidth,
        loadWidths,
        keepWidths,
        applyWidths,
        MIN_WIDTH,
        MAX_WIDTH,
        MIN_TITLE,
        MAX_TITLE,
    }
    components.board.columnWidths ++> components.board.DisplayMenu { resetWidths }
    components.common.Chevron ++> components.board.DisplayMenu { Chevron }
    components.ui.dropdown_menu ++> components.board.DisplayMenu {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
        DropdownMenuItem,
        DropdownMenuCheckboxItem,
        DropdownMenuSeparator,
    }
    components.board.BoardSearch ++> components.board.FilterBar { BoardSearch }
    components.board.DisplayMenu ++> components.board.FilterBar { DisplayMenu }
    components.board.FilterMenu ++> components.board.FilterBar { FilterMenu, optionLabel }
    components.board.FilterSheet ++> components.board.FilterBar { FilterSheet }
    components.ui.button ++> components.board.FilterBar { Button }
    models ++> components.board.FilterBar { MemberView }
    components.ui.dropdown_menu ++> components.board.FilterMenu {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
        DropdownMenuItem,
        DropdownMenuRadioGroup,
        DropdownMenuRadioItem,
        DropdownMenuSeparator,
        DropdownMenuSub,
        DropdownMenuSubTrigger,
        DropdownMenuSubContent,
    }
    components.ui.button ++> components.board.FilterSheet { Button }
    components.ui.checkbox ++> components.board.FilterSheet { Checkbox }
    components.ui.select ++> components.board.FilterSheet {
        Select,
        SelectTrigger,
        SelectValue,
        SelectContent,
        SelectItem,
    }
    components.ui.sheet ++> components.board.FilterSheet {
        Sheet,
        SheetContent,
        SheetHeader,
        SheetTitle,
    }
    components.ui.button ++> components.board.FilteredEmpty { Button }
    constants ++> components.board.GitHubChip { MERGE_SUGGEST_STATUSES }
    lib.run ++> components.board.GitHubChip { launch }
    models ++> components.board.GitHubChip { TaskRow }
    components.common.DatePicker ++> components.board.MoveDialog { DatePicker }
    components.common.KindGlyph ++> components.board.MoveDialog { KindGlyph }
    components.common.glyphs ++> components.board.MoveDialog { Spinner }
    components.ui.button ++> components.board.MoveDialog { Button }
    components.ui.dialog ++> components.board.MoveDialog {
        Dialog,
        DialogContent,
        DialogHeader,
        DialogTitle,
        DialogDescription,
        DialogFooter,
    }
    components.ui.input ++> components.board.MoveDialog { Input }
    components.ui.label ++> components.board.MoveDialog { Label }
    components.ui.select ++> components.board.MoveDialog {
        Select,
        SelectTrigger,
        SelectValue,
        SelectContent,
        SelectItem,
    }
    components.ui.textarea ++> components.board.MoveDialog { Textarea }
    models ++> components.board.MoveDialog { MemberView }
    components.ui.dropdown_menu ++> components.board.MoveMenu {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
        DropdownMenuLabel,
        DropdownMenuItem,
    }
    lib.run ++> components.board.MoveMenu { launch }
    models ++> components.board.MoveMenu { StepView }
    components.board.sheet.NewTaskChips ++> components.board.NewTaskDialog { NewTaskChips }
    components.board.sheet.NewTaskMore ++> components.board.NewTaskDialog { NewTaskMore }
    components.common.AiMark ++> components.board.NewTaskDialog { AiMark }
    components.common.glyphs ++> components.board.NewTaskDialog { Spinner }
    components.ui.button ++> components.board.NewTaskDialog { Button }
    components.ui.dialog ++> components.board.NewTaskDialog {
        Dialog,
        DialogContent,
        DialogTitle,
        DialogDescription,
    }
    components.ui.switch ++> components.board.NewTaskDialog { Switch }
    lib.run ++> components.board.NewTaskDialog { launch }
    models ++> components.board.NewTaskDialog { Project, MemberView }
    components.ui.button ++> components.board.NoFlowLine { Button }
    components.board.TaskCells ++> components.board.ProposalRow { ROW_COLUMNS }
    components.common.AiMark ++> components.board.ProposalRow { AiMark }
    components.common.Avatar ++> components.board.ProposalRow { AvatarStack }
    lib.dates ++> components.board.ProposalRow { prettyDay }
    components.board.MoveMenu ++> components.board.RowMove { MoveMenu }
    lib.run ++> components.board.RowMove { launch }
    models ++> components.board.RowMove { TaskRow }
    lib.run ++> components.board.RowShell { launch }
    components.board.RowShell ++> components.board.StepGroup { DRAG_TYPE }
    components.board.StepHeader ++> components.board.StepGroup { StepHeader }
    components.board.TaskLine ++> components.board.StepGroup { TaskLine }
    lib.run ++> components.board.StepGroup { launch }
    models ++> components.board.StepGroup { TaskRow }
    components.common.AiMark ++> components.board.StepHeader { AiMark }
    components.common.StepBadge ++> components.board.StepHeader { StepIcon }
    components.board.AiChip ++> components.board.TaskCells { AiChip }
    components.board.GitHubChip ++> components.board.TaskCells { ghNumber, ghHref }
    components.board.taskFacts ++> components.board.TaskCells { dueWords, isLate }
    components.common.Avatar ++> components.board.TaskCells { AvatarStack }
    models ++> components.board.TaskCells { TaskRow }
    components.board.AgentRuns ++> components.board.TaskDialog { AgentRuns }
    components.board.Checklist ++> components.board.TaskDialog { ChecklistEditor }
    components.board.MoveMenu ++> components.board.TaskDialog { routeFrom }
    components.board.TravelLog ++> components.board.TaskDialog { TravelLog }
    components.board.sheet.AddFields ++> components.board.TaskDialog { AddFields }
    components.board.sheet.IssueMaker ++> components.board.TaskDialog { IssueMaker }
    components.board.sheet.LinkRow ++> components.board.TaskDialog { LinkRow }
    components.board.sheet.PeoplePicker ++> components.board.TaskDialog { PeoplePicker }
    components.board.sheet.PropRow ++> components.board.TaskDialog {
        PropRow,
        GHOST_SELECT,
        GHOST_INPUT,
        GHOST_DATE,
    }
    components.board.sheet.SheetFamily ++> components.board.TaskDialog { SheetFamily }
    components.board.sheet.SheetFooter ++> components.board.TaskDialog { SheetFooter }
    components.board.sheet.SheetHead ++> components.board.TaskDialog { SheetHead }
    components.board.sheet.SheetNotes ++> components.board.TaskDialog { SheetNotes }
    components.common.Avatar ++> components.board.TaskDialog { AvatarStack }
    components.common.DatePicker ++> components.board.TaskDialog { DatePicker }
    components.common.PriorityIcon ++> components.board.TaskDialog { PriorityIcon }
    components.common.StepName ++> components.board.TaskDialog { StepName }
    components.ui.input ++> components.board.TaskDialog { Input }
    components.ui.select ++> components.board.TaskDialog {
        Select,
        SelectTrigger,
        SelectValue,
        SelectContent,
        SelectItem,
    }
    components.ui.sheet ++> components.board.TaskDialog {
        Sheet,
        SheetContent,
        SheetTitle,
        SheetDescription,
    }
    lib.run ++> components.board.TaskDialog { launch }
    models ++> components.board.TaskDialog {
        Project,
        MemberView,
        RepoView,
        StepView,
        RoleView,
        TaskRow,
        TaskView,
    }
    services.tasks.tasks ++> components.board.TaskDialog { GetTask }
    components.board.GitHubChip ++> components.board.TaskLine { GitHubChip, suggestsDone }
    components.board.RowMove ++> components.board.TaskLine { RowMove }
    components.board.RowShell ++> components.board.TaskLine { RowShell }
    components.board.TaskCells ++> components.board.TaskLine { TaskCells, ROW_COLUMNS }
    components.board.TaskMetaLine ++> components.board.TaskLine { TaskMetaLine }
    components.board.TaskTitle ++> components.board.TaskLine { TaskTitle }
    components.board.taskFacts ++> components.board.TaskLine { alertLine }
    models ++> components.board.TaskLine { TaskRow }
    components.board.AiChip ++> components.board.TaskMetaLine { AiChip }
    components.board.GitHubChip ++> components.board.TaskMetaLine { ghNumber }
    components.board.taskFacts ++> components.board.TaskMetaLine { dueWords, isLate }
    components.common.Avatar ++> components.board.TaskMetaLine { AvatarStack }
    models ++> components.board.TaskMetaLine { TaskRow }
    components.common.PriorityIcon ++> components.board.TaskTitle { PriorityIcon }
    components.common.StepBadge ++> components.board.TaskTitle { StepIcon }
    models ++> components.board.TaskTitle { TaskRow }
    lib.dates ++> components.board.TravelLog { todayIso, daysUntil, prettyDay }
    models ++> components.board.TravelLog { LogEntry, LogPage }
    services.log.log ++> components.board.TravelLog { ListLogEntries }
    components.board.sheet.PropRow ++> components.board.sheet.IssueMaker { PropRow }
    components.common.glyphs ++> components.board.sheet.IssueMaker { Spinner }
    components.ui.button ++> components.board.sheet.IssueMaker { Button }
    components.ui.select ++> components.board.sheet.IssueMaker {
        Select,
        SelectTrigger,
        SelectValue,
        SelectContent,
        SelectItem,
    }
    models ++> components.board.sheet.IssueMaker { RepoView }
    components.board.sheet.PropRow ++> components.board.sheet.LinkRow { PropRow, GHOST_INPUT }
    components.ui.input ++> components.board.sheet.LinkRow { Input }
    components.board.sheet.PeoplePicker ++> components.board.sheet.NewTaskChips { PeoplePicker }
    components.common.DatePicker ++> components.board.sheet.NewTaskChips { DatePicker }
    components.common.StepName ++> components.board.sheet.NewTaskChips { StepName }
    components.ui.select ++> components.board.sheet.NewTaskChips {
        Select,
        SelectTrigger,
        SelectValue,
        SelectContent,
        SelectItem,
    }
    models ++> components.board.sheet.NewTaskChips { Project, MemberView }
    components.board.sheet.PropRow ++> components.board.sheet.NewTaskMore {
        PropRow,
        GHOST_INPUT,
        GHOST_DATE,
    }
    components.common.DatePicker ++> components.board.sheet.NewTaskMore { DatePicker }
    components.ui.input ++> components.board.sheet.NewTaskMore { Input }
    components.ui.dropdown_menu ++> components.board.sheet.PeoplePicker {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
        DropdownMenuLabel,
        DropdownMenuSeparator,
        DropdownMenuCheckboxItem,
    }
    lib.run ++> components.board.sheet.PeoplePicker { launch }
    models ++> components.board.sheet.PeoplePicker { MemberView }
    lib.run ++> components.board.sheet.SheetFamily { launch }
    models ++> components.board.sheet.SheetFamily { TaskRow }
    components.common.glyphs ++> components.board.sheet.SheetFooter { Spinner }
    components.ui.button ++> components.board.sheet.SheetFooter { Button }
    lib.run ++> components.board.sheet.SheetFooter { launch }
    components.board.MoveMenu ++> components.board.sheet.SheetHead { MoveMenu }
    components.common.CommandPalette ++> components.board.sheet.SheetHead { PageIcon }
    components.common.StepName ++> components.board.sheet.SheetHead { StepName }
    components.common.glyphs ++> components.board.sheet.SheetHead { Spinner }
    components.ui.dropdown_menu ++> components.board.sheet.SheetHead {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
        DropdownMenuItem,
    }
    components.common.Markdown ++> components.board.sheet.SheetNotes { Markdown }
    components.ui.button ++> components.board.sheet.SheetNotes { Button }
    components.ui.skeleton ++> components.board.sheet.SheetNotes { Skeleton }
    components.ui.textarea ++> components.board.sheet.SheetNotes { Textarea }
    lib.run ++> components.board.sheet.SheetNotes { launch }
    lib.dates ++> components.board.taskFacts { daysUntil, prettyDay, dueTone }
    models ++> components.board.taskFacts { TaskRow }
    components.common.Avatar ++> components.chrome.AccountMenu { Avatar }
    components.common.CommandPalette ++> components.chrome.AccountMenu { PageIcon }
    components.ui.dropdown_menu ++> components.chrome.AccountMenu {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
        DropdownMenuItem,
        DropdownMenuLabel,
        DropdownMenuSeparator,
        DropdownMenuRadioGroup,
        DropdownMenuRadioItem,
    }
    lib.theme ++> components.chrome.AccountMenu { THEME_CHOICES }
    lib.run ++> components.chrome.ChromeEvents { launch }
    components.chrome.AccountMenu ++> components.chrome.PhoneHeader { AccountMenu }
    components.chrome.Mark ++> components.chrome.PhoneHeader { Mark }
    components.common.CommandPalette ++> components.chrome.PhoneHeader { PageIcon }
    components.chrome.Mark ++> components.chrome.SetupBar { Mark }
    components.common.CommandPalette ++> components.chrome.SetupBar { PageIcon }
    lib.auth ++> components.chrome.Shortcuts { jacIsLoggedIn }
    lib.run ++> components.chrome.Shortcuts { launch }
    components.chrome.AccountMenu ++> components.chrome.Sidebar { AccountMenu }
    components.chrome.Mark ++> components.chrome.Sidebar { Mark }
    components.chrome.SidebarAi ++> components.chrome.Sidebar { SidebarAi }
    components.chrome.SidebarLink ++> components.chrome.Sidebar { SidebarLink, ITEM, ITEM_ON }
    components.chrome.SidebarProjects ++> components.chrome.Sidebar { SidebarProjects }
    components.common.AiMark ++> components.chrome.Sidebar { AiMark }
    components.common.CommandPalette ++> components.chrome.Sidebar { PageIcon }
    components.chrome.SidebarLink ++> components.chrome.SidebarAi {
        ITEM,
        ITEM_ON,
        ITEM_OFF,
        isCurrent,
    }
    components.common.AiMark ++> components.chrome.SidebarAi { AiMark }
    lib.workspace ++> components.chrome.SidebarAi { cachedAiOpen }
    components.common.CommandPalette ++> components.chrome.SidebarLink { PageIcon }
    components.chrome.SidebarLink ++> components.chrome.SidebarProjects { ITEM, ITEM_ON, ITEM_OFF }
    components.common.CommandPalette ++> components.chrome.SidebarProjects { PageIcon }
    components.common.ProjectDot ++> components.chrome.SidebarProjects { projectDot }
    lib.filters ++> components.chrome.SidebarProjects { defaultProject }
    lib.project ++> components.chrome.SidebarProjects { currentProject, pickProject }
    lib.workspace ++> components.chrome.SidebarProjects { cachedProjects }
    models ++> components.chrome.SidebarProjects { Project }
    components.chrome.SidebarLink ++> components.chrome.TabBar { isCurrent }
    components.common.AiMark ++> components.chrome.TabBar { AiMark }
    components.common.CommandPalette ++> components.chrome.TabBar { PageIcon }
    components.common.KindGlyph ++> components.chrome.Toasts { KindGlyph }
    components.common.glyphs ++> components.chrome.Toasts { WarnIcon }
    components.ui.toaster ++> components.chrome.Toasts { Toaster }
    components.common.glyphs ++> components.common.Busy { Spinner }
    components.common.Avatar ++> components.common.CommandPalette { AvatarStack }
    components.common.StepName ++> components.common.CommandPalette { StepName }
    components.ui.dialog ++> components.common.CommandPalette { Dialog, DialogContent, DialogTitle }
    constants ++> components.common.CommandPalette { STATUS_KIND }
    lib.auth ++> components.common.CommandPalette { jacLogout }
    lib.run ++> components.common.CommandPalette { launch }
    lib.theme ++> components.common.CommandPalette { setThemePref, isDarkNow }
    models ++> components.common.CommandPalette { TaskRow, StepView, TaskPage }
    services.flowlines.flowlines ++> components.common.CommandPalette { GetFlowLine }
    services.tasks.tasks ++> components.common.CommandPalette { ListTasks }
    components.ui.button ++> components.common.DatePicker { Button }
    components.ui.dropdown_menu ++> components.common.DatePicker {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
    }
    lib.run ++> components.common.DatePicker { launch }
    components.common.glyphs ++> components.common.ErrorNote { WarnIcon }
    components.common.ErrorNote ++> components.common.FilterSets { ErrorNote }
    components.common.glyphs ++> components.common.FilterSets { Spinner }
    components.ui.button ++> components.common.FilterSets { Button }
    components.ui.dialog ++> components.common.FilterSets {
        Dialog,
        DialogContent,
        DialogHeader,
        DialogTitle,
        DialogDescription,
        DialogFooter,
    }
    components.ui.dropdown_menu ++> components.common.FilterSets {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
        DropdownMenuLabel,
        DropdownMenuRadioGroup,
        DropdownMenuRadioItem,
        DropdownMenuItem,
        DropdownMenuSeparator,
    }
    components.ui.input ++> components.common.FilterSets { Input }
    components.workspace.ConfirmDialog ++> components.common.FilterSets { ConfirmDialog }
    lib.filters ++> components.common.FilterSets { filterKey, filterSummary }
    lib.run ++> components.common.FilterSets { launch }
    lib.workspace ++> components.common.FilterSets { forgetWorkspace }
    models ++> components.common.FilterSets { MemberView, FilterSetView }
    services.filters.filters ++> components.common.FilterSets { SaveFilterSet, DeleteFilterSet }
    components.common.AiMark ++> components.common.LineBar { AiMark }
    components.common.StepBadge ++> components.common.LineBar { StepIcon }
    components.common.glyphs ++> components.common.LoadFailed { WarnIcon, Spinner }
    components.ui.button ++> components.common.LoadFailed { Button }
    lib.utils ++> components.common.Markdown { cn }
    components.common.ProjectLine ++> components.common.ProjectHead { ProjectLine }
    models ++> components.common.ProjectHead { Project }
    components.common.Chevron ++> components.common.ProjectLine { Chevron }
    components.common.ProjectDot ++> components.common.ProjectLine { ProjectDot }
    components.ui.dropdown_menu ++> components.common.ProjectLine {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
        DropdownMenuRadioGroup,
        DropdownMenuRadioItem,
    }
    lib.project ++> components.common.ProjectLine { pickProject }
    models ++> components.common.ProjectLine { Project }
    components.common.KindGlyph ++> components.common.StepBadge { KindGlyph }
    components.dashboard.BurnUpPlot ++> components.dashboard.BurnUpChart { BurnUpPlot }
    components.dashboard.ChartAxes ++> components.dashboard.BurnUpChart {
        niceTop,
        YAxis,
        Gridlines,
        XLabels,
    }
    components.dashboard.ChartTip ++> components.dashboard.BurnUpChart { SeriesKey, ChartTip }
    components.dashboard.Panel ++> components.dashboard.BurnUpChart { Panel }
    components.dashboard.ChartTip ++> components.dashboard.BurnUpPlot { colX }
    components.dashboard.ChartTip ++> components.dashboard.DayChart { ChartTip }
    components.common.KindGlyph ++> components.dashboard.FirstRun { KindGlyph }
    components.dashboard.Panel ++> components.dashboard.FirstRun { Panel }
    components.ui.button ++> components.dashboard.FirstRun { Button }
    components.ui.select ++> components.dashboard.HistoryFilters {
        Select,
        SelectTrigger,
        SelectValue,
        SelectContent,
        SelectItem,
    }
    components.dashboard.NeedsRow ++> components.dashboard.NeedsGroup { NeedsRow }
    components.common.Avatar ++> components.dashboard.NeedsRow { Avatar }
    components.common.StepBadge ++> components.dashboard.NeedsRow { StepIcon }
    components.dashboard.NeedsGroup ++> components.dashboard.NeedsYou { NeedsGroup }
    components.dashboard.Panel ++> components.dashboard.NeedsYou { Panel, PANEL_LINK }
    components.ui.skeleton ++> components.dashboard.NeedsYou { Skeleton }
    components.common.Busy ++> components.dashboard.OverTime { Busy }
    components.common.LoadFailed ++> components.dashboard.OverTime { LoadFailed }
    components.dashboard.BurnUpChart ++> components.dashboard.OverTime { BurnUpChart }
    components.dashboard.HistoryTable ++> components.dashboard.OverTime { HistoryTable }
    components.dashboard.Panel ++> components.dashboard.OverTime { Panel }
    components.ui.skeleton ++> components.dashboard.OverTime { Skeleton }
    lib.dates ++> components.dashboard.OverTime { prettyDay }
    components.ui.skeleton ++> components.dashboard.OverviewFigures { Skeleton }
    components.dashboard.Panel ++> components.dashboard.PeopleTable { Panel, EmptyLine }
    components.dashboard.PersonRow ++> components.dashboard.PeopleTable { PersonRow }
    components.ui.skeleton ++> components.dashboard.PeopleTable { Skeleton }
    components.common.Avatar ++> components.dashboard.PeopleUpdates { Avatar }
    components.dashboard.Panel ++> components.dashboard.PeopleUpdates { Panel }
    components.ui.skeleton ++> components.dashboard.PeopleUpdates { Skeleton }
    components.common.Avatar ++> components.dashboard.PersonRow { Avatar }
    components.dashboard.Panel ++> components.dashboard.ProjectBars { Panel, EmptyLine }
    components.dashboard.ProjectRow ++> components.dashboard.ProjectBars {
        ProjectRow,
        ProjectLegend,
    }
    components.ui.skeleton ++> components.dashboard.ProjectBars { Skeleton }
    components.common.AiMark ++> components.dashboard.StandupButton { AiMark }
    components.dashboard.DayChart ++> components.dashboard.ThisWeek { DayChart }
    components.dashboard.Panel ++> components.dashboard.ThisWeek { Panel }
    components.ui.skeleton ++> components.dashboard.ThisWeek { Skeleton }
    components.dashboard.Panel ++> components.dashboard.ThroughputChart { Panel, PANEL_LINK }
    components.dashboard.WeekBars ++> components.dashboard.ThroughputChart { WeekBars }
    components.ui.skeleton ++> components.dashboard.ThroughputChart { Skeleton }
    lib.run ++> components.dashboard.ThroughputChart { launch }
    components.dashboard.ChartTip ++> components.dashboard.WeekBars { ChartTip }
    constants ++> components.dashboard.needsRows { STATUS_KIND, KIND_COLORS }
    lib.dates ++> components.dashboard.needsRows { daysUntil, prettyDay }
    models ++> components.dashboard.needsRows { StepView, TaskRow }
    components.ui.button ++> components.flowlines.EdgeActions { Button }
    lib.run ++> components.flowlines.EdgeActions { launch }
    components.flowlines.EdgeActions ++> components.flowlines.EdgeEditor { EdgeActions }
    components.flowlines.EdgeGithub ++> components.flowlines.EdgeEditor { EdgeGithub }
    components.flowlines.EdgePicks ++> components.flowlines.EdgeEditor { EdgePicks }
    components.flowlines.kinds ++> components.flowlines.EdgeEditor { TRIGGER_PICKS }
    components.ui.input ++> components.flowlines.EdgeEditor { Input }
    lib.run ++> components.flowlines.EdgeEditor { launch }
    components.flowlines.kinds ++> components.flowlines.EdgeGithub { triggerNote }
    components.ui.input ++> components.flowlines.EdgeGithub { Input }
    components.ui.switch ++> components.flowlines.EdgeGithub { Switch }
    lib.run ++> components.flowlines.EdgeGithub { launch }
    lib.run ++> components.flowlines.EdgePicks { launch }
    components.ui.button ++> components.flowlines.EditActions { Button }
    components.ui.dropdown_menu ++> components.flowlines.EditActions {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
        DropdownMenuItem,
        DropdownMenuSeparator,
    }
    lib.run ++> components.flowlines.EditActions { launch }
    components.common.glyphs ++> components.flowlines.EditGuide { WarnIcon }
    components.flowlines.EdgeEditor ++> components.flowlines.FlowCanvas { EdgeEditor }
    components.flowlines.LaneLabels ++> components.flowlines.FlowCanvas { LaneLabels }
    components.flowlines.StepNode ++> components.flowlines.FlowCanvas { StepNode }
    components.flowlines.geometry ++> components.flowlines.FlowCanvas {
        NODE_H,
        CHIP_H,
        CHIP_PAD_X,
        detailOf,
        nodeRects,
        nodeTitles,
        link,
        cubicAt,
        cubicSamples,
        placeChips,
    }
    components.flowlines.kinds ++> components.flowlines.FlowCanvas {
        DOT_FILL,
        CARRY_LABEL,
        colorKey,
        triggerNote,
        ownerWord,
        nodeCount,
    }
    components.flowlines.lanes ++> components.flowlines.FlowCanvas {
        LANE_LABEL_W,
        laneRects,
        laneWires,
    }
    components.ui.button ++> components.flowlines.FlowCanvas { Button }
    lib.run ++> components.flowlines.FlowCanvas { launch }
    models ++> components.flowlines.FlowCanvas { StepView }
    components.common.KindGlyph ++> components.flowlines.FlowKey { KindGlyph }
    components.common.glyphs ++> components.flowlines.FlowKey { WarnIcon }
    components.flowlines.RolesPopover ++> components.flowlines.FlowKey { RolesPopover }
    components.flowlines.kinds ++> components.flowlines.FlowKey { KIND_LABEL, KIND_TONE }
    components.ui.skeleton ++> components.flowlines.FlowSkeleton { Skeleton }
    components.ui.input ++> components.flowlines.FlowTitle { Input }
    components.ui.skeleton ++> components.flowlines.FlowTitle { Skeleton }
    lib.run ++> components.flowlines.FlowTitle { launch }
    components.flowlines.EditActions ++> components.flowlines.FlowToolbar { EditActions }
    components.flowlines.ViewSwitches ++> components.flowlines.FlowToolbar { ViewSwitches }
    components.flowlines.ZoomControls ++> components.flowlines.FlowToolbar { ZoomControls }
    components.ui.button ++> components.flowlines.FlowToolbar { Button }
    lib.run ++> components.flowlines.FlowToolbar { launch }
    components.flowlines.lanes ++> components.flowlines.LaneLabels { LANE_LABEL_W }
    lib.run ++> components.flowlines.LaneLabels { launch }
    components.ui.button ++> components.flowlines.NewStepForm { Button }
    components.ui.input ++> components.flowlines.NewStepForm { Input }
    lib.run ++> components.flowlines.NewStepForm { launch }
    components.flowlines.kinds ++> components.flowlines.NodeMeta { ownerWord, nodeCount }
    models ++> components.flowlines.NodeMeta { StepView }
    components.ui.popover ++> components.flowlines.RolesPopover {
        Popover,
        PopoverTrigger,
        PopoverContent,
    }
    components.common.AiMark ++> components.flowlines.StepAiCard { AiMark }
    components.common.AiMark ++> components.flowlines.StepAiChip { AiMark }
    components.flowlines.kinds ++> components.flowlines.StepFacts {
        KIND_LABEL,
        ownerWord,
        ruleWords,
    }
    models ++> components.flowlines.StepFacts { StepView }
    components.common.glyphs ++> components.flowlines.StepInspector { Spinner }
    components.flowlines.StepAiCard ++> components.flowlines.StepInspector { StepAiCard }
    components.flowlines.StepLinks ++> components.flowlines.StepInspector { StepLinks }
    components.flowlines.StepPeek ++> components.flowlines.StepInspector { StepPeek }
    components.flowlines.StepRules ++> components.flowlines.StepInspector { StepRules }
    components.flowlines.StepSettings ++> components.flowlines.StepInspector { StepSettings }
    components.flowlines.StepSheetHead ++> components.flowlines.StepInspector { StepSheetHead }
    components.ui.button ++> components.flowlines.StepInspector { Button }
    lib.run ++> components.flowlines.StepInspector { launch }
    models ++> components.flowlines.StepInspector { StepView }
    components.common.StepBadge ++> components.flowlines.StepKindPicker { StepIcon }
    components.flowlines.kinds ++> components.flowlines.StepKindPicker {
        KIND_LABEL,
        KIND_HINT,
        COLOR_KEYS,
        DOT_FILL,
        colorKey,
    }
    constants ++> components.flowlines.StepKindPicker { STEP_KINDS }
    lib.run ++> components.flowlines.StepKindPicker { launch }
    lib.run ++> components.flowlines.StepLinks { launch }
    models ++> components.flowlines.StepLinks { StepView }
    components.flowlines.StepListRow ++> components.flowlines.StepList { StepListRow }
    components.flowlines.kinds ++> components.flowlines.StepList { CARRY_LABEL, triggerNote }
    models ++> components.flowlines.StepList { StepView }
    components.common.StepBadge ++> components.flowlines.StepListRow { StepBadge }
    components.flowlines.CountChip ++> components.flowlines.StepListRow { CountChip }
    components.flowlines.kinds ++> components.flowlines.StepListRow { colorKey }
    lib.run ++> components.flowlines.StepListRow { launch }
    models ++> components.flowlines.StepListRow { StepView }
    components.common.StepBadge ++> components.flowlines.StepNode { StepIcon }
    components.flowlines.NodeMeta ++> components.flowlines.StepNode { NodeMeta }
    components.flowlines.NodePorts ++> components.flowlines.StepNode { NodePorts }
    components.flowlines.NodeTitles ++> components.flowlines.StepNode { NodeTitles }
    components.flowlines.StepAiChip ++> components.flowlines.StepNode { StepAiChip }
    components.flowlines.kinds ++> components.flowlines.StepNode { colorKey }
    lib.run ++> components.flowlines.StepNode { launch }
    models ++> components.flowlines.StepNode { StepView }
    models ++> components.flowlines.StepPeek { StepView }
    components.ui.switch ++> components.flowlines.StepRules { Switch }
    lib.run ++> components.flowlines.StepRules { launch }
    components.flowlines.StepKindPicker ++> components.flowlines.StepSettings { StepKindPicker }
    components.ui.input ++> components.flowlines.StepSettings { Input }
    components.ui.select ++> components.flowlines.StepSettings {
        Select,
        SelectTrigger,
        SelectValue,
        SelectContent,
        SelectItem,
    }
    lib.run ++> components.flowlines.StepSettings { launch }
    components.common.StepBadge ++> components.flowlines.StepSheetHead { StepIcon }
    components.flowlines.kinds ++> components.flowlines.StepSheetHead { colorKey }
    lib.run ++> components.flowlines.StepSheetHead { launch }
    models ++> components.flowlines.StepSheetHead { StepView }
    components.flowlines.StepTaskRow ++> components.flowlines.StepTaskList { StepTaskRow }
    components.ui.skeleton ++> components.flowlines.StepTaskList { Skeleton }
    lib.run ++> components.flowlines.StepTaskList { launch }
    models ++> components.flowlines.StepTaskList { TaskRow }
    components.common.Avatar ++> components.flowlines.StepTaskRow { AvatarStack }
    components.common.PriorityIcon ++> components.flowlines.StepTaskRow { PriorityIcon }
    lib.dates ++> components.flowlines.StepTaskRow { dueTone, dueLabel, prettyDay }
    lib.run ++> components.flowlines.StepTaskRow { launch }
    models ++> components.flowlines.StepTaskRow { TaskRow }
    components.flowlines.StepAiCard ++> components.flowlines.StepTasksPanel { StepAiCard }
    components.flowlines.StepFacts ++> components.flowlines.StepTasksPanel { StepFacts }
    components.flowlines.StepSheetHead ++> components.flowlines.StepTasksPanel { StepSheetHead }
    components.flowlines.StepTaskList ++> components.flowlines.StepTasksPanel { StepTaskList }
    components.ui.button ++> components.flowlines.StepTasksPanel { Button }
    lib.dates ++> components.flowlines.StepTasksPanel { todayIso }
    models ++> components.flowlines.StepTasksPanel { StepView, TaskRow }
    components.common.StepName ++> components.flowlines.TemplatePicker { StepName }
    components.common.glyphs ++> components.flowlines.TemplatePicker { Spinner }
    components.flowlines.kinds ++> components.flowlines.TemplatePicker { colorKey }
    components.ui.badge ++> components.flowlines.TemplatePicker { Badge }
    components.ui.button ++> components.flowlines.TemplatePicker { Button }
    constants ++> components.flowlines.TemplatePicker { FLOW_LINE_TEMPLATES }
    lib.run ++> components.flowlines.TemplatePicker { launch }
    components.flowlines.controls ++> components.flowlines.ViewSwitches { Segmented }
    components.common.glyphs ++> components.flowlines.WipeDialog { Spinner }
    components.ui.button ++> components.flowlines.WipeDialog { Button }
    components.ui.dialog ++> components.flowlines.WipeDialog {
        Dialog,
        DialogContent,
        DialogHeader,
        DialogTitle,
        DialogDescription,
        DialogFooter,
    }
    lib.run ++> components.flowlines.WipeDialog { launch }
    components.ui.skeleton ++> components.flowlines.ZoomControls { Skeleton }
    lib.run ++> components.flowlines.ZoomControls { launch }
    lib.run ++> components.flowlines.controls { launch }
    models ++> components.flowlines.geometry { StepView }
    models ++> components.flowlines.kinds { StepView }
    components.flowlines.geometry ++> components.flowlines.lanes {
        NODE_W,
        MIN_NODE_W,
        MAX_NODE_W,
        DETAIL_LOW,
        CHIP_H,
        detailOf,
        nodeTitles,
        nodeHeight,
        polySamples,
    }
    models ++> components.flowlines.lanes { StepView, RoleView, MemberView }
    components.ui.switch ++> components.github.AutomationRow { Switch }
    components.common.glyphs ++> components.github.ConnectCard { Spinner }
    components.ui.button ++> components.github.ConnectCard { Button }
    components.workspace.icons ++> components.github.ConnectCard { IconGithub, IconCheck, IconLock }
    components.common.StepName ++> components.github.IssueImportTable { StepName }
    components.common.glyphs ++> components.github.IssueImportTable { Spinner }
    components.ui.button ++> components.github.IssueImportTable { Button }
    components.ui.checkbox ++> components.github.IssueImportTable { Checkbox }
    components.ui.select ++> components.github.IssueImportTable {
        Select,
        SelectTrigger,
        SelectValue,
        SelectContent,
        SelectItem,
    }
    components.ui.skeleton ++> components.github.IssueImportTable { Skeleton }
    components.workspace.icons ++> components.github.IssueImportTable { IconExternal }
    models ++> components.github.IssueImportTable { Project, StepView, GhIssueRow }
    components.common.glyphs ++> components.github.PrTable { Spinner }
    components.ui.button ++> components.github.PrTable { Button }
    components.ui.skeleton ++> components.github.PrTable { Skeleton }
    components.workspace.icons ++> components.github.PrTable { IconExternal }
    models ++> components.github.PrTable { GhPrRow }
    components.common.glyphs ++> components.github.ReconnectBanner { Spinner, WarnIcon }
    components.ui.button ++> components.github.ReconnectBanner { Button }
    components.github.AutomationRow ++> components.github.RepoAutomation { AutomationRow }
    models ++> components.github.RepoAutomation { RepoView }
    components.common.glyphs ++> components.github.RepoPicker { Spinner }
    components.ui.button ++> components.github.RepoPicker { Button }
    components.ui.dialog ++> components.github.RepoPicker {
        Dialog,
        DialogContent,
        DialogHeader,
        DialogTitle,
    }
    components.ui.input ++> components.github.RepoPicker { Input }
    components.ui.label ++> components.github.RepoPicker { Label }
    components.ui.select ++> components.github.RepoPicker {
        Select,
        SelectTrigger,
        SelectValue,
        SelectContent,
        SelectItem,
    }
    components.ui.skeleton ++> components.github.RepoPicker { Skeleton }
    components.workspace.icons ++> components.github.RepoPicker { IconCheck }
    lib.run ++> components.github.RepoPicker { launch }
    models ++> components.github.RepoPicker { Project, GhRepoRow }
    components.ui.button ++> components.github.RepoRail { Button }
    components.ui.skeleton ++> components.github.RepoRail { Skeleton }
    components.workspace.icons ++> components.github.RepoRail { IconPlus }
    models ++> components.github.RepoRail { RepoView }
    components.landing.PrimaryCta ++> components.landing.ClosingCta { PrimaryCta }
    components.landing.Spine ++> components.landing.ClosingCta { SpineStep }
    components.landing.Spine ++> components.landing.Faq { SpineStep, StepCopy }
    components.common.AiMark ++> components.landing.HandOffCards { AiMark }
    components.common.StepBadge ++> components.landing.HandOffCards { StepIcon }
    components.landing.PrimaryCta ++> components.landing.Hero { PrimaryCta }
    components.landing.SiteMenu ++> components.landing.Hero { REPO_URL }
    components.ui.button ++> components.landing.PrimaryCta { Button }
    components.landing.ShotBar ++> components.landing.ProductShot { ShotBar }
    components.landing.ShotGroup ++> components.landing.ProductShot { ShotGroup }
    components.landing.ShotHead ++> components.landing.ProductShot { ShotHead }
    components.landing.ShotSidebar ++> components.landing.ProductShot { ShotSidebar }
    components.landing.shotData ++> components.landing.ProductShot { SHOT_STEPS }
    components.common.AiMark ++> components.landing.ShotGroup { AiMark }
    components.common.Avatar ++> components.landing.ShotGroup { AvatarStack }
    components.common.StepBadge ++> components.landing.ShotGroup { StepIcon }
    components.landing.shotData ++> components.landing.ShotGroup { ShotRow, ShotStep }
    components.common.AiMark ++> components.landing.ShotHead { AiMark }
    components.common.StepBadge ++> components.landing.ShotHead { StepIcon }
    components.landing.shotData ++> components.landing.ShotHead { SHOT_STEPS }
    components.common.AiMark ++> components.landing.ShotSidebar { AiMark }
    components.landing.Wordmark ++> components.landing.ShotSidebar { RouteMark }
    components.landing.SiteMenu ++> components.landing.SiteFooter { DOCS_URL, REPO_URL }
    components.landing.Wordmark ++> components.landing.SiteFooter { RouteMark }
    components.landing.SiteMenu ++> components.landing.SiteNav { SiteMenu, SECTIONS, DOCS_URL }
    components.landing.Wordmark ++> components.landing.SiteNav { Wordmark }
    components.ui.button ++> components.landing.SiteNav { Button }
    components.landing.Spine ++> components.landing.StepConnect { SpineStep, StepCopy }
    components.common.StepBadge ++> components.landing.StepDraw { StepIcon }
    components.landing.Spine ++> components.landing.StepDraw { SpineStep, StepCopy }
    components.landing.HandOffCards ++> components.landing.StepHandOff { HandOffCards }
    components.landing.Spine ++> components.landing.StepHandOff { SpineStep, StepCopy }
    components.landing.Spine ++> components.landing.StepMove { SpineStep, StepCopy }
    components.common.StepBadge ++> components.landing.StepSee { StepIcon }
    components.landing.Spine ++> components.landing.StepSee { SpineStep, StepCopy }
    components.common.glyphs ++> components.projects.ProjectDialog { Spinner }
    components.ui.button ++> components.projects.ProjectDialog { Button }
    components.ui.dialog ++> components.projects.ProjectDialog {
        Dialog,
        DialogContent,
        DialogHeader,
        DialogTitle,
        DialogFooter,
    }
    components.ui.input ++> components.projects.ProjectDialog { Input }
    components.ui.label ++> components.projects.ProjectDialog { Label }
    components.ui.textarea ++> components.projects.ProjectDialog { Textarea }
    lib.run ++> components.projects.ProjectDialog { launch }
    models ++> components.projects.ProjectDialog { RepoView }
    components.common.Avatar ++> components.projects.ProjectTable { AvatarStack }
    components.ui.skeleton ++> components.projects.ProjectTable { Skeleton }
    components.workspace.RowActions ++> components.projects.ProjectTable { RowActions }
    models ++> components.projects.ProjectTable { Project, RepoView, MemberView }
    components.roadmap.LabelCell ++> components.roadmap.RoadmapAxis { LabelCell, LABEL_OFFSET }
    components.roadmap.span ++> components.roadmap.RoadmapAxis { dayNumber, isoOfDay }
    lib.dates ++> components.roadmap.RoadmapAxis { prettyDay }
    components.roadmap.span ++> components.roadmap.RoadmapBar { spanStyle }
    components.ui.button ++> components.roadmap.RoadmapEmpty { Button }
    components.common.StepBadge ++> components.roadmap.RoadmapGroup { StepIcon }
    components.roadmap.RoadmapRow ++> components.roadmap.RoadmapGroup { RoadmapRow }
    components.common.StepBadge ++> components.roadmap.RoadmapRow { StepIcon }
    components.roadmap.LabelCell ++> components.roadmap.RoadmapRow { LabelCell }
    components.roadmap.RoadmapBar ++> components.roadmap.RoadmapRow { RoadmapBar }
    components.roadmap.TodayMark ++> components.roadmap.RoadmapRow { TodayMark }
    lib.dates ++> components.roadmap.RoadmapRow { prettyDay, dueTone, dueLabel }
    models ++> components.roadmap.RoadmapRow { TaskRow }
    components.roadmap.LabelCell ++> components.roadmap.RoadmapSkeleton { LabelCell }
    components.ui.skeleton ++> components.roadmap.RoadmapSkeleton { Skeleton }
    lib.session ++> components.roadmap.RoadmapSkeleton { ROADMAP_SHAPE_KEY }
    components.common.Busy ++> components.roadmap.RoadmapToolbar { Busy }
    components.common.Chevron ++> components.roadmap.RoadmapToolbar { Chevron }
    components.ui.button ++> components.roadmap.RoadmapToolbar { Button }
    components.roadmap.RoadmapAxis ++> components.roadmap.Timeline { RoadmapAxis, WeekLines }
    components.roadmap.RoadmapGroup ++> components.roadmap.Timeline { RoadmapGroup }
    components.roadmap.RoadmapSkeleton ++> components.roadmap.Timeline { RoadmapSkeleton }
    components.roadmap.span ++> components.roadmap.Timeline { dayNumber, isoOfDay }
    lib.session ++> components.roadmap.Timeline { ROADMAP_SHAPE_KEY }
    components.ui.dropdown_menu ++> components.roster.AssignMenu {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
        DropdownMenuCheckboxItem,
        DropdownMenuItem,
        DropdownMenuSeparator,
    }
    components.workspace.icons ++> components.roster.AssignMenu { IconChevron, IconCheck }
    lib.run ++> components.roster.AssignMenu { launch }
    components.common.Avatar ++> components.roster.MemberDialog { Avatar }
    components.common.glyphs ++> components.roster.MemberDialog { Spinner }
    components.flowlines.kinds ++> components.roster.MemberDialog { COLOR_KEYS, DOT_FILL }
    components.ui.button ++> components.roster.MemberDialog { Button }
    components.ui.dialog ++> components.roster.MemberDialog {
        Dialog,
        DialogContent,
        DialogHeader,
        DialogTitle,
        DialogDescription,
        DialogFooter,
    }
    components.ui.input ++> components.roster.MemberDialog { Input }
    components.ui.label ++> components.roster.MemberDialog { Label }
    components.workspace.icons ++> components.roster.MemberDialog { IconCheck, IconX }
    lib.run ++> components.roster.MemberDialog { launch }
    models ++> components.roster.MemberDialog { Project }
    components.common.Avatar ++> components.roster.MemberTable { Avatar }
    components.roster.AssignMenu ++> components.roster.MemberTable { AssignMenu }
    components.ui.skeleton ++> components.roster.MemberTable { Skeleton }
    components.workspace.RowActions ++> components.roster.MemberTable { RowActions }
    models ++> components.roster.MemberTable { Project, MemberView }
    components.common.glyphs ++> components.setup.FlowStep { Spinner }
    components.setup.SetupParts ++> components.setup.FlowStep { StepTitle, SaveError }
    components.setup.TemplateCard ++> components.setup.FlowStep { TemplateCard }
    components.ui.button ++> components.setup.FlowStep { Button }
    constants ++> components.setup.FlowStep { FLOW_LINE_TEMPLATES }
    components.common.Avatar ++> components.setup.PeopleStep { Avatar }
    components.setup.PersonForm ++> components.setup.PeopleStep { PersonForm }
    components.setup.SetupParts ++> components.setup.PeopleStep { StepTitle, SaveError }
    components.ui.button ++> components.setup.PeopleStep { Button }
    models ++> components.setup.PeopleStep { MemberView }
    components.common.glyphs ++> components.setup.PersonForm { Spinner }
    components.setup.SetupParts ++> components.setup.PersonForm { FieldError }
    components.ui.button ++> components.setup.PersonForm { Button }
    components.ui.input ++> components.setup.PersonForm { Input }
    components.ui.label ++> components.setup.PersonForm { Label }
    components.common.glyphs ++> components.setup.SetupParts { WarnIcon }
    components.common.KindGlyph ++> components.setup.SetupProgress { KindGlyph }
    components.common.glyphs ++> components.setup.TeamStep { Spinner }
    components.setup.SetupParts ++> components.setup.TeamStep { StepTitle, FieldError, SaveError }
    components.ui.button ++> components.setup.TeamStep { Button }
    components.ui.input ++> components.setup.TeamStep { Input }
    components.ui.label ++> components.setup.TeamStep { Label }
    components.common.StepBadge ++> components.setup.TemplateCard { StepIcon }
    lib.utils ++> components.ui.badge { cn }
    lib.utils ++> components.ui.button { cn }
    lib.utils ++> components.ui.card { cn }
    lib.utils ++> components.ui.checkbox { cn }
    components.ui.button ++> components.ui.dialog { buttonVariants }
    lib.utils ++> components.ui.dialog { cn }
    lib.utils ++> components.ui.dropdown_menu { cn }
    lib.utils ++> components.ui.input { cn }
    lib.utils ++> components.ui.label { cn }
    lib.utils ++> components.ui.popover { cn }
    lib.utils ++> components.ui.select { cn }
    lib.utils ++> components.ui.separator { cn }
    components.ui.button ++> components.ui.sheet { Button }
    lib.utils ++> components.ui.sheet { cn }
    lib.utils ++> components.ui.skeleton { cn }
    lib.utils ++> components.ui.switch { cn }
    lib.utils ++> components.ui.table { cn }
    lib.utils ++> components.ui.tabs { cn }
    lib.utils ++> components.ui.textarea { cn }
    components.common.glyphs ++> components.workspace.ConfirmDialog { Spinner }
    components.ui.button ++> components.workspace.ConfirmDialog { Button }
    components.ui.dialog ++> components.workspace.ConfirmDialog {
        Dialog,
        DialogContent,
        DialogHeader,
        DialogTitle,
        DialogDescription,
        DialogFooter,
    }
    components.ui.skeleton ++> components.workspace.GithubFrame { Skeleton }
    components.workspace.SectionPanel ++> components.workspace.GithubFrame { FLUSH }
    lib.session ++> components.workspace.GithubFrame { GITHUB_KEY }
    components.ui.button ++> components.workspace.GithubHead { Button }
    components.workspace.icons ++> components.workspace.GithubHead { IconSync }
    components.ui.select ++> components.workspace.GithubListBar {
        Select,
        SelectTrigger,
        SelectValue,
        SelectContent,
        SelectItem,
    }
    components.ui.button ++> components.workspace.GithubNoRepo { Button }
    components.workspace.icons ++> components.workspace.GithubNoRepo { IconPlus }
    components.ui.switch ++> components.workspace.GithubRepoRow { Switch }
    models ++> components.workspace.GithubRepoRow { RepoView }
    components.ui.button ++> components.workspace.GithubRepoTable { Button }
    components.workspace.GithubRepoRow ++> components.workspace.GithubRepoTable {
        GithubRepoRow,
        REPO_COLS,
    }
    components.workspace.icons ++> components.workspace.GithubRepoTable { IconPlus }
    models ++> components.workspace.GithubRepoTable { RepoView }
    components.ui.input ++> components.workspace.GithubSearchBox { Input }
    components.workspace.icons ++> components.workspace.GithubSearchBox { IconSearch, IconX }
    lib.run ++> components.workspace.GithubSearchBox { launch }
    components.common.Chevron ++> components.workspace.GithubSection { Chevron }
    components.common.Reveal ++> components.workspace.GithubSection { Reveal }
    components.github.ConnectCard ++> components.workspace.GithubSection { ConnectCard }
    components.github.IssueImportTable ++> components.workspace.GithubSection { IssueImportTable }
    components.github.PrTable ++> components.workspace.GithubSection { PrTable }
    components.github.ReconnectBanner ++> components.workspace.GithubSection { ReconnectBanner }
    components.github.RepoAutomation ++> components.workspace.GithubSection { RepoAutomation }
    components.github.RepoPicker ++> components.workspace.GithubSection { RepoPicker }
    components.github.RepoRail ++> components.workspace.GithubSection { RepoRail }
    components.ui.button ++> components.workspace.GithubSection { Button }
    components.workspace.ConfirmDialog ++> components.workspace.GithubSection { ConfirmDialog }
    components.workspace.GithubFrame ++> components.workspace.GithubSection { GithubFrame }
    components.workspace.GithubHead ++> components.workspace.GithubSection {
        GithubConnNote,
        GithubConnActions,
    }
    components.workspace.GithubListBar ++> components.workspace.GithubSection { GithubListBar }
    components.workspace.GithubNoRepo ++> components.workspace.GithubSection { GithubNoRepo }
    components.workspace.GithubRepoTable ++> components.workspace.GithubSection { GithubRepoTable }
    components.workspace.GithubSearchBox ++> components.workspace.GithubSection { GithubSearchBox }
    components.workspace.SectionPanel ++> components.workspace.GithubSection { SectionPanel, FLUSH }
    components.workspace.icons ++> components.workspace.GithubSection { IconGithub }
    lib.run ++> components.workspace.GithubSection { launch, promised }
    lib.session ++> components.workspace.GithubSection { GITHUB_KEY }
    lib.workspace ++> components.workspace.GithubSection { loadWorkspace, forgetWorkspace }
    models ++> components.workspace.GithubSection {
        Project,
        RepoView,
        StepView,
        GithubConnectionView,
        GhRepoRow,
        GhIssueRow,
        GhPrRow,
    }
    services.github.github ++> components.workspace.GithubSection {
        GithubStatus,
        StartGithubInstall,
        CompleteGithubInstall,
        DisconnectGithub,
        ListGithubRepos,
        ListRepoIssues,
        ListRepoPulls,
        SearchRepoItems,
        ImportIssues,
        SetRepoAutoSync,
        SetRepoAutoDone,
        SetRepoAutoClose,
        SetRepoLabelSync,
        SyncGithub,
    }
    services.roster.roster ++> components.workspace.GithubSection { ListRepos, AddRepo }
    components.common.AiMark ++> components.workspace.OrganizationSection { AiMark }
    components.common.glyphs ++> components.workspace.OrganizationSection { Spinner }
    components.ui.button ++> components.workspace.OrganizationSection { Button }
    components.ui.input ++> components.workspace.OrganizationSection { Input }
    components.ui.skeleton ++> components.workspace.OrganizationSection { Skeleton }
    components.workspace.SectionPanel ++> components.workspace.OrganizationSection { SectionPanel }
    components.workspace.SettingRow ++> components.workspace.OrganizationSection { SettingRow }
    lib.run ++> components.workspace.OrganizationSection { launch }
    lib.session ++> components.workspace.OrganizationSection {
        fetchProfile,
        patchProfile,
        cachedOrgName,
    }
    components.common.Reveal ++> components.workspace.PeopleSection { Reveal }
    components.roster.MemberTable ++> components.workspace.PeopleSection { MemberTable }
    components.ui.button ++> components.workspace.PeopleSection { Button }
    components.ui.input ++> components.workspace.PeopleSection { Input }
    components.workspace.SectionPanel ++> components.workspace.PeopleSection { SectionPanel }
    components.workspace.icons ++> components.workspace.PeopleSection { IconPlus, IconSearch }
    models ++> components.workspace.PeopleSection { Project, MemberView }
    components.workspace.SectionPanel ++> components.workspace.PreferencesSection { SectionPanel }
    components.workspace.SettingRow ++> components.workspace.PreferencesSection { SettingRow }
    lib.theme ++> components.workspace.PreferencesSection { getThemePref, setThemePref }
    components.common.Reveal ++> components.workspace.ProjectsSection { Reveal }
    components.projects.ProjectDialog ++> components.workspace.ProjectsSection { ProjectDialog }
    components.projects.ProjectTable ++> components.workspace.ProjectsSection { ProjectTable }
    components.ui.button ++> components.workspace.ProjectsSection { Button }
    components.workspace.ConfirmDialog ++> components.workspace.ProjectsSection { ConfirmDialog }
    components.workspace.SectionPanel ++> components.workspace.ProjectsSection { SectionPanel }
    components.workspace.icons ++> components.workspace.ProjectsSection { IconPlus }
    lib.workspace ++> components.workspace.ProjectsSection { forgetWorkspace }
    models ++> components.workspace.ProjectsSection { Project, RepoView, MemberView }
    services.projects.projects ++> components.workspace.ProjectsSection {
        SaveProject,
        ArchiveProject,
    }
    services.roster.roster ++> components.workspace.ProjectsSection { AddRepo, RemoveRepo }
    components.common.AiMark ++> components.workspace.RoleAiChips { AiMark }
    constants ++> components.workspace.RoleAiChips { AI_RESPONSIBILITIES }
    models ++> components.workspace.RoleAiChips { ResponsibilityView }
    components.ui.button ++> components.workspace.RoleForm { Button }
    components.ui.input ++> components.workspace.RoleForm { Input }
    lib.run ++> components.workspace.RoleForm { launch }
    components.common.StepName ++> components.workspace.RoleRow { StepName }
    components.roster.AssignMenu ++> components.workspace.RoleRow { AssignMenu }
    components.workspace.RoleAiChips ++> components.workspace.RoleRow { RoleAiChips }
    components.workspace.RowActions ++> components.workspace.RoleRow { RowActions }
    models ++> components.workspace.RoleRow { StepView, ResponsibilityView }
    components.ui.skeleton ++> components.workspace.RolesFrame { Skeleton }
    components.workspace.RoleRow ++> components.workspace.RolesFrame { ROLE_GRID }
    components.common.Reveal ++> components.workspace.RolesSection { Reveal }
    components.ui.button ++> components.workspace.RolesSection { Button }
    components.workspace.ConfirmDialog ++> components.workspace.RolesSection { ConfirmDialog }
    components.workspace.RoleForm ++> components.workspace.RolesSection { RoleForm }
    components.workspace.RoleRow ++> components.workspace.RolesSection { RoleRow }
    components.workspace.RolesFrame ++> components.workspace.RolesSection { RolesFrame, RolesHeads }
    components.workspace.SectionPanel ++> components.workspace.RolesSection { SectionPanel }
    components.workspace.icons ++> components.workspace.RolesSection { IconPlus }
    lib.workspace ++> components.workspace.RolesSection { forgetWorkspace }
    models ++> components.workspace.RolesSection {
        MemberView,
        RoleView,
        StepView,
        ResponsibilityView,
    }
    services.roster.roster ++> components.workspace.RolesSection {
        SaveRole,
        DeleteRole,
        SetMemberRoles,
    }
    components.ui.button ++> components.workspace.RowActions { Button }
    components.ui.dropdown_menu ++> components.workspace.RowActions {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
        DropdownMenuItem,
        DropdownMenuSeparator,
    }
    components.workspace.icons ++> components.workspace.RowActions { IconMore }
    components.workspace.SectionHeader ++> components.workspace.SectionPanel { SectionHeader }
    lib.run ++> components.workspace.WorkspaceRail { launch }
    components.ui.button ++> components.workspace.roles.AddResponsibility { Button }
    components.workspace.icons ++> components.workspace.roles.AddResponsibility { IconPlus }
    components.workspace.roles.AddResponsibility ++> components.workspace.roles.Responsibilities {
        AddResponsibility,
    }
    components.workspace.roles.ResponsibilityEditor ++> components.workspace.roles.Responsibilities {
        ResponsibilityEditor,
    }
    components.workspace.roles.ResponsibilityLine ++> components.workspace.roles.Responsibilities {
        ResponsibilityLine,
    }
    constants ++> components.workspace.roles.Responsibilities { AI_RESPONSIBILITIES }
    models ++> components.workspace.roles.Responsibilities { ResponsibilityView, StepView }
    services.agents.agents ++> components.workspace.roles.Responsibilities {
        SaveResponsibility,
        DeleteResponsibility,
    }
    components.common.AiMark ++> components.workspace.roles.ResponsibilityEditor { AiMark }
    components.common.glyphs ++> components.workspace.roles.ResponsibilityEditor { Spinner }
    components.ui.button ++> components.workspace.roles.ResponsibilityEditor { Button }
    components.ui.dialog ++> components.workspace.roles.ResponsibilityEditor {
        Dialog,
        DialogContent,
        DialogHeader,
        DialogTitle,
        DialogDescription,
        DialogFooter,
    }
    components.workspace.roles.ResponsibilityFields ++> components.workspace.roles.ResponsibilityEditor {
        ResponsibilityFields,
    }
    lib.run ++> components.workspace.roles.ResponsibilityEditor { launch }
    models ++> components.workspace.roles.ResponsibilityEditor { StepView }
    components.ui.input ++> components.workspace.roles.ResponsibilityFields { Input }
    components.ui.label ++> components.workspace.roles.ResponsibilityFields { Label }
    components.ui.switch ++> components.workspace.roles.ResponsibilityFields { Switch }
    components.ui.textarea ++> components.workspace.roles.ResponsibilityFields { Textarea }
    components.workspace.roles.ResponsibilityScope ++> components.workspace.roles.ResponsibilityFields {
        ResponsibilityScope,
    }
    constants ++> components.workspace.roles.ResponsibilityFields { AGENT_LIMITS }
    models ++> components.workspace.roles.ResponsibilityFields { StepView }
    components.ui.switch ++> components.workspace.roles.ResponsibilityLine { Switch }
    components.ui.label ++> components.workspace.roles.ResponsibilityScope { Label }
    components.workspace.icons ++> components.workspace.roles.ResponsibilityScope { IconCheck }
    components.workspace.roles.SendBackNote ++> components.workspace.roles.ResponsibilityScope {
        SendBackNote,
    }
    models ++> components.workspace.roles.ResponsibilityScope { StepView }
    models ++> components.workspace.roles.SendBackNote { StepView }
    constants ++> lib.agents { AGENT_TOOLS, AGENT_DUTIES, AGENT_EVENTS }
    models ++> lib.agents { AgentView, StepView }
    lib.agents ++> lib.canvas { toolKind, covers, whenText, modelReady, nodeId }
    models ++> lib.canvas { AgentView, StepView, RoleView, Canvas, CanvasNode, CanvasEdge }
    constants ++> lib.filters { BOARD_FILTERS }
    lib.session ++> lib.filters { BOARD_FILTERS_KEY }
    models ++> lib.filters { Project, MemberView }
    lib.auth ++> lib.session { jacIsLoggedIn, jacLogout, signedInName }
    lib.project ++> lib.session { PROJECT_KEY }
    lib.run ++> lib.session { shared, Kept }
    lib.workspace ++> lib.session { forgetWorkspace }
    models ++> lib.session { OrganizationView }
    services.workspace.workspace ++> lib.session { GetOrganization, SaveOrganization }
    lib.run ++> lib.voice { launch }
    lib.run ++> lib.workspace { shared, Kept }
    services.workspace.workspace ++> lib.workspace { GetWorkspace }
    components.agents.canvas.AgentCanvas ++> pages.agent { AgentCanvas }
    components.agents.canvas.CanvasPalette ++> pages.agent { CanvasPalette }
    components.agents.canvas.NodeInspector ++> pages.agent { NodeInspector }
    components.common.AiMark ++> pages.agent { AiMark }
    components.common.LoadFailed ++> pages.agent { LoadFailed }
    components.ui.button ++> pages.agent { Button }
    components.ui.skeleton ++> pages.agent { Skeleton }
    lib.agents ++> pages.agent { startCanvas, statusOf, modelLabel, nodeId }
    lib.canvas ++> pages.agent { newNode, findNode, flowProblems, roleName, drawnOf, canvasOf }
    lib.workspace ++> pages.agent { loadWorkspace, forgetWorkspace }
    models ++> pages.agent { AgentView, RoleView, StepView }
    services.agents.crew ++> pages.agent { ListAgents, SaveAgent, SaveAgentCanvas }
    services.agents.keys ++> pages.agent { ListAiKeys }
    components.agents.AgentsPanel ++> pages.ai { AgentsPanel }
    components.agents.AiTabs ++> pages.ai { AiTabs, AI_TABS }
    components.agents.KeysPanel ++> pages.ai { KeysPanel }
    components.ai.AiStatus ++> pages.ai { AiStatus }
    components.ai.AiSwitch ++> pages.ai { AiSwitch }
    components.ai.RolePanel ++> pages.ai { RolePanel }
    components.ai.RunList ++> pages.ai { RunList }
    components.ai.WhatIsSent ++> pages.ai { WhatIsSent }
    components.common.LoadFailed ++> pages.ai { LoadFailed }
    lib.run ++> pages.ai { together }
    lib.workspace ++> pages.ai { loadWorkspace, forgetWorkspace }
    models ++> pages.ai {
        AgentRunLine,
        ResponsibilityView,
        RoleView,
        StepView,
        AgentRunPage,
        AiSettings,
    }
    services.agents.agents ++> pages.ai { ListResponsibilities, ListAgentRuns, RetryRun, CancelRun }
    components.board.BoardActions ++> pages.board { BoardActions }
    components.board.BoardSkeleton ++> pages.board { BoardSkeleton, rememberGroups }
    components.board.ColumnHeads ++> pages.board { ColumnHeads }
    components.board.FilterBar ++> pages.board { FilterBar }
    components.board.FilteredEmpty ++> pages.board { FilteredEmpty }
    components.board.MoveDialog ++> pages.board { MoveDialog }
    components.board.NewTaskDialog ++> pages.board { NewTaskDialog }
    components.board.NoFlowLine ++> pages.board { NoFlowLine }
    components.board.OlderDone ++> pages.board { OlderDone }
    components.board.ProposalRow ++> pages.board { ProposalRow }
    components.board.StepGroup ++> pages.board { StepGroup }
    components.board.TaskDialog ++> pages.board { TaskDialog }
    components.common.FilterSets ++> pages.board { FilterSetMenu }
    components.common.LineBar ++> pages.board { LineBar }
    components.common.LoadFailed ++> pages.board { LoadFailed, StaleDataStrip }
    components.common.ProjectHead ++> pages.board { ProjectHead }
    components.common.Reveal ++> pages.board { Reveal }
    components.flowlines.kinds ++> pages.board { moveRefusal }
    constants ++> pages.board { STATUSES, STATUS_KIND, KIND_STATUS, KIND_COLORS }
    lib.auth ++> pages.board { jacIsLoggedIn }
    lib.dates ++> pages.board { todayIso, dueTone }
    lib.filters ++> pages.board {
        defaultProject,
        filterKey,
        filterValue,
        trimFilters,
        readBoardFilters,
        keepBoardFilters,
    }
    lib.project ++> pages.board { currentProject, pickProject }
    lib.proposal ++> pages.board { currentProposal }
    lib.run ++> pages.board { launch, together }
    lib.utils ++> pages.board { fmtEstimate, parseEstimate }
    lib.workspace ++> pages.board { rememberWorkspace, forgetWorkspace, cachedProjects }
    models ++> pages.board {
        Project,
        MemberView,
        TaskRow,
        TaskView,
        StepView,
        RepoView,
        RoleView,
        FilterSetView,
        TaskPage,
    }
    services.board.board ++> pages.board { BoardSnapshot }
    services.filters.filters ++> pages.board { SetBoardFilters }
    services.github.events ++> pages.board { DrainGithubEvents }
    services.github.github ++> pages.board { SyncGithub, CreateIssueFromTask }
    services.projects.projects ++> pages.board { AssignToProject }
    services.tasks.tasks ++> pages.board {
        ListTasks,
        GetTask,
        CreateTask,
        UpdateTask,
        MoveTask,
        SetMoveInfo,
        DeleteTask,
    }
    components.board.TaskDialog ++> pages.flowlines { TaskDialog }
    components.common.LoadFailed ++> pages.flowlines { LoadFailed }
    components.common.ProjectHead ++> pages.flowlines { ProjectHead }
    components.common.Reveal ++> pages.flowlines { Reveal }
    components.flowlines.EditGuide ++> pages.flowlines { EditGuide }
    components.flowlines.FlowCanvas ++> pages.flowlines { FlowCanvas }
    components.flowlines.FlowKey ++> pages.flowlines { FlowKey }
    components.flowlines.FlowSkeleton ++> pages.flowlines { FlowSkeleton }
    components.flowlines.FlowTitle ++> pages.flowlines { FlowTitle }
    components.flowlines.FlowToolbar ++> pages.flowlines { FlowToolbar }
    components.flowlines.NewStepForm ++> pages.flowlines { NewStepForm }
    components.flowlines.StepInspector ++> pages.flowlines { StepInspector }
    components.flowlines.StepList ++> pages.flowlines { StepList }
    components.flowlines.StepTasksPanel ++> pages.flowlines { StepTasksPanel }
    components.flowlines.TemplatePicker ++> pages.flowlines { TemplatePicker }
    components.flowlines.WipeDialog ++> pages.flowlines { WipeDialog }
    components.flowlines.geometry ++> pages.flowlines {
        hitRect,
        nodeRects,
        stepXY,
        clampZoom,
        nextStop,
        detailOf,
        NODE_W,
        NODE_H,
    }
    components.flowlines.kinds ++> pages.flowlines { DOT_FILL, colorKey, moveRefusal }
    components.flowlines.lanes ++> pages.flowlines {
        laneLayout,
        laneRects,
        laneFitCap,
        LANE_ZOOM_CAP,
        LANE_ZOOM_MIN,
        LANE_LABEL_W,
        LANE_LABEL_NARROW,
    }
    components.ui.button ++> pages.flowlines { Button }
    components.ui.sheet ++> pages.flowlines { Sheet, SheetContent, SheetTitle, SheetDescription }
    constants ++> pages.flowlines { KIND_STATUS }
    lib.filters ++> pages.flowlines { defaultProject }
    lib.project ++> pages.flowlines { currentProject, pickProject }
    lib.run ++> pages.flowlines { together }
    lib.utils ++> pages.flowlines { fmtEstimate, parseEstimate }
    lib.workspace ++> pages.flowlines { loadWorkspace, forgetWorkspace, cachedProjects }
    models ++> pages.flowlines {
        Project,
        StepView,
        TaskRow,
        TaskView,
        MemberView,
        RoleView,
        TaskPage,
    }
    services.flowlines.flowlines ++> pages.flowlines {
        GetFlowLine,
        ApplyTemplate,
        SaveStep,
        MoveStep,
        DeleteStep,
        DeleteFlowLine,
        LinkTransition,
        LabelTransition,
        UnlinkTransition,
        SetStepRules,
        RenameFlowLine,
        ListStepTasks,
    }
    services.projects.projects ++> pages.flowlines { AssignToProject }
    services.tasks.tasks ++> pages.flowlines { UpdateTask, DeleteTask }
    pages.workspace ++> pages.github { page as WorkspacePage }
    components.landing.ClosingCta ++> pages.index { ClosingCta }
    components.landing.Faq ++> pages.index { Faq }
    components.landing.Hero ++> pages.index { Hero }
    components.landing.ProductShot ++> pages.index { ProductShot }
    components.landing.SiteFooter ++> pages.index { SiteFooter }
    components.landing.SiteNav ++> pages.index { SiteNav }
    components.landing.StepConnect ++> pages.index { StepConnect }
    components.landing.StepDraw ++> pages.index { StepDraw }
    components.landing.StepHandOff ++> pages.index { StepHandOff }
    components.landing.StepMove ++> pages.index { StepMove }
    components.landing.StepSee ++> pages.index { StepSee }
    lib.auth ++> pages.index { jacIsLoggedIn }
    lib.session ++> pages.index { checkSession }
    components.assistant.AssistantDock ++> pages.layout { AssistantDock }
    components.chrome.ChromeEvents ++> pages.layout { ChromeEvents }
    components.chrome.PhoneHeader ++> pages.layout { PhoneHeader }
    components.chrome.SetupBar ++> pages.layout { SetupBar }
    components.chrome.Shortcuts ++> pages.layout { Shortcuts }
    components.chrome.Sidebar ++> pages.layout { Sidebar }
    components.chrome.SidebarLink ++> pages.layout { isCurrent }
    components.chrome.TabBar ++> pages.layout { TabBar }
    components.chrome.Toasts ++> pages.layout { Toasts }
    components.common.CommandPalette ++> pages.layout { CommandPalette, NAV_PAGES, modKey }
    lib.auth ++> pages.layout { jacIsLoggedIn, jacLogout }
    lib.run ++> pages.layout { launch }
    lib.session ++> pages.layout {
        cachedOrgName,
        cachedAccount,
        rememberOrgName,
        rememberAccount,
        forgetSession,
        fetchMe,
    }
    lib.theme ++> pages.layout { getThemePref, applyTheme, watchTheme, setThemePref }
    components.auth.AuthBand ++> pages.login { AuthBand }
    components.auth.AuthGlyphs ++> pages.login { ClockGlyph }
    components.auth.PasswordField ++> pages.login { PasswordField }
    components.auth.SsoButtons ++> pages.login { SsoButtons }
    components.common.glyphs ++> pages.login { Spinner, WarnIcon }
    components.landing.Wordmark ++> pages.login { Wordmark }
    components.ui.button ++> pages.login { Button }
    components.ui.input ++> pages.login { Input }
    components.ui.label ++> pages.login { Label }
    lib.auth ++> pages.login { jacIsLoggedIn, jacLogin, jacSignup }
    lib.session ++> pages.login { forgetSession, checkSession, rememberAccount }
    lib.signup ++> pages.login { signupProblem }
    components.common.LoadFailed ++> pages.overview { LoadFailed }
    components.common.Reveal ++> pages.overview { Reveal }
    components.dashboard.FirstRun ++> pages.overview { FirstRun }
    components.dashboard.HistoryFilters ++> pages.overview { HistoryFilters }
    components.dashboard.NeedsYou ++> pages.overview { NeedsYou }
    components.dashboard.OverTime ++> pages.overview { OverTime }
    components.dashboard.OverviewFigures ++> pages.overview { OverviewFigures }
    components.dashboard.PeopleTable ++> pages.overview { PeopleTable }
    components.dashboard.PeopleUpdates ++> pages.overview { PeopleUpdates }
    components.dashboard.ProjectBars ++> pages.overview { ProjectBars }
    components.dashboard.StandupButton ++> pages.overview { StandupButton }
    components.dashboard.ThisWeek ++> pages.overview { ThisWeek }
    components.dashboard.ThroughputChart ++> pages.overview { ThroughputChart }
    components.dashboard.needsRows ++> pages.overview {
        DAY_LABELS,
        relDay,
        plural,
        countAll,
        splitNames,
        stepChip,
        workRow,
        dueRow,
        withBlocked,
        withReview,
        group,
    }
    components.ui.skeleton ++> pages.overview { Skeleton }
    constants ++> pages.overview { FLOW_LINE_TEMPLATES }
    lib.dates ++> pages.overview { todayIso, daysUntil, prettyDay }
    lib.run ++> pages.overview { launch, shared, Kept }
    lib.session ++> pages.overview { fetchOrgName, cachedOrgName, OVERVIEW_SHAPE_KEY }
    lib.workspace ++> pages.overview { loadWorkspace }
    models ++> pages.overview {
        Project,
        MemberView,
        StepView,
        TaskRow,
        TaskTotals,
        LogTotals,
        WeeklyHistory,
        TaskPage,
    }
    services.insights.insights ++> pages.overview { OverviewSnapshot }
    services.tasks.tasks ++> pages.overview { TaskHistory, ListTasks }
    components.board.TaskDialog ++> pages.roadmap { TaskDialog }
    components.common.LineBar ++> pages.roadmap { LineBar }
    components.common.LoadFailed ++> pages.roadmap { LoadFailed }
    components.common.ProjectHead ++> pages.roadmap { ProjectHead }
    components.common.Reveal ++> pages.roadmap { Reveal }
    components.flowlines.kinds ++> pages.roadmap { colorKey, moveRefusal }
    components.roadmap.RoadmapEmpty ++> pages.roadmap { RoadmapEmpty }
    components.roadmap.RoadmapNotes ++> pages.roadmap { RoadmapNotes }
    components.roadmap.RoadmapToolbar ++> pages.roadmap { RoadmapToolbar }
    components.roadmap.Timeline ++> pages.roadmap { RoadmapTimeline }
    components.roadmap.span ++> pages.roadmap { shiftIso, mondayOf }
    constants ++> pages.roadmap { STATUSES, STATUS_KIND, KIND_STATUS, KIND_COLORS }
    lib.dates ++> pages.roadmap { todayIso, prettyDay, dueTone }
    lib.filters ++> pages.roadmap { defaultProject }
    lib.project ++> pages.roadmap { currentProject }
    lib.utils ++> pages.roadmap { fmtEstimate, parseEstimate }
    lib.workspace ++> pages.roadmap { loadWorkspace, forgetWorkspace, cachedProjects }
    models ++> pages.roadmap { Project, MemberView, TaskRow, TaskView, StepView, RoleView }
    services.projects.projects ++> pages.roadmap { AssignToProject }
    services.roadmap.roadmap ++> pages.roadmap { RoadmapSnapshot }
    services.roster.roster ++> pages.roadmap { ListMembers }
    services.tasks.tasks ++> pages.roadmap { UpdateTask, DeleteTask }
    components.setup.FlowStep ++> pages.setup { FlowStep }
    components.setup.PeopleStep ++> pages.setup { PeopleStep }
    components.setup.SetupProgress ++> pages.setup { SetupProgress }
    components.setup.TeamStep ++> pages.setup { TeamStep }
    components.ui.skeleton ++> pages.setup { Skeleton }
    constants ++> pages.setup { FLOW_LINE_TEMPLATES }
    lib.session ++> pages.setup { fetchProfile, patchProfile }
    lib.workspace ++> pages.setup { forgetWorkspace }
    models ++> pages.setup { MemberView }
    services.flowlines.flowlines ++> pages.setup { ApplyTemplate, GetFlowLine }
    services.projects.projects ++> pages.setup { ListProjects, SaveProject, AssignToProject }
    services.roster.roster ++> pages.setup { ListMembers, SaveMember }
    components.roster.MemberDialog ++> pages.workspace { MemberDialog }
    components.workspace.ConfirmDialog ++> pages.workspace { ConfirmDialog }
    components.workspace.GithubSection ++> pages.workspace { GithubSection }
    components.workspace.OrganizationSection ++> pages.workspace { OrganizationSection }
    components.workspace.PeopleSection ++> pages.workspace { PeopleSection }
    components.workspace.PreferencesSection ++> pages.workspace { PreferencesSection }
    components.workspace.ProjectsSection ++> pages.workspace { ProjectsSection }
    components.workspace.RolesSection ++> pages.workspace { RolesSection }
    components.workspace.WorkspaceRail ++> pages.workspace { WorkspaceRail }
    components.workspace.sections ++> pages.workspace { SECTIONS, askedSection, currentFromAddress }
    lib.run ++> pages.workspace { launch, together }
    lib.workspace ++> pages.workspace { loadWorkspace, forgetWorkspace }
    models ++> pages.workspace {
        Project,
        MemberView,
        RoleView,
        RepoView,
        StepView,
        ResponsibilityView,
        AiSettings,
    }
    services.agents.agents ++> pages.workspace { ListResponsibilities }
    services.projects.projects ++> pages.workspace { AssignToProject, UnassignFromProject }
    services.roster.roster ++> pages.workspace {
        ListMembers,
        SaveMember,
        ListRoles,
        SetMemberRoles,
        ArchiveMember,
    }
    constants ++> review.engine { AGENT_LIMITS }
    review.github ++> review.engine { gh }
    review.model ++> review.engine { Creds, KeyedModel, ProviderRefused, AnswerUnread }
    review.github ++> review.post { gh }
    review.engine ++> review.service { run_review }
    review.github ++> review.service { gh }
    review.post ++> review.service { post_review }
    constants ++> services.agents.agents { AI_RESPONSIBILITIES, AGENT_LIMITS }
    models ++> services.agents.agents {
        Role,
        Roles,
        Task,
        Responsibility,
        AgentRuns,
        AgentRun,
        WorkflowStep,
        AiSettings,
        ResponsibilityView,
        AgentRunView,
        AgentRunLine,
        AgentRunPage,
        responsibility_view,
        agent_run_view,
        agent_runs_box,
        ai_enabled,
        resolve,
        owned,
        on_attached,
        settle_ai,
        note_ai_outcome,
        projects_of,
    }
    review.service ++> services.agents.agents { review_ping }
    services.sharedindex ++> services.agents.agents { note_queued }
    services.util ++> services.agents.agents { now_iso, page_bounds, shift_day, today_iso }
    constants ++> services.agents.crew {
        AGENT_TOOLS,
        AGENT_EVENTS,
        AGENT_MODES,
        AGENT_NODE_TYPES,
        AGENT_SETUP,
    }
    models ++> services.agents.crew {
        Agent,
        Agents,
        AgentView,
        Role,
        Project,
        WorkflowStep,
        agent_view,
        agents_box,
        resolve,
        owned,
        on_attached,
        Canvas,
        CanvasNode,
        CanvasEdge,
    }
    services.agents.keys ++> services.agents.crew { refusal, read_keys, provider_info }
    services.util ++> services.agents.crew { now_iso }
    constants ++> services.agents.keys { AI_PROVIDERS }
    models ++> services.agents.keys {
        Agent,
        Agents,
        AiKeys,
        AiProvider,
        AiProviders,
        ProviderView,
        ai_providers_box,
    }
    services.util ++> services.agents.keys { now_iso, today_iso }
    constants ++> services.agents.runner { AGENT_LIMITS }
    models ++> services.agents.runner {
        Task,
        WorkflowStep,
        Agent,
        Responsibility,
        agent_reviews,
        AgentRun,
        AgentRuns,
        GithubConnection,
        note_lead,
        resolve,
        owned,
        agent_run_key,
        runs_of_task,
        settle_ai,
        note_ai_outcome,
    }
    review.service ++> services.agents.runner { review_pr }
    services.agents.keys ++> services.agents.runner {
        provider_credentials,
        tokens_left,
        note_tokens,
    }
    services.agents.metrics ++> services.agents.runner { note_run }
    services.agents.runs ++> services.agents.runner { catalogue_name }
    services.github.util ++> services.agents.runner { installation_token, lease_owner }
    services.log.log ++> services.agents.runner { record_task_event }
    services.sharedindex ++> services.agents.runner {
        workspace_root,
        queued_workspaces,
        drop_queued,
        acquire_lease,
        release_lease,
    }
    services.tasks.tasks ++> services.agents.runner { follow_trigger }
    constants ++> services.agents.runs { AI_RESPONSIBILITIES, AGENT_LIMITS }
    models ++> services.agents.runs {
        Agent,
        Task,
        WorkflowStep,
        AgentRun,
        responsibilities_on_step,
        agents_on_step,
        active_run,
        agent_runs_box,
        agent_run_key,
        ai_enabled,
        on_attached,
        settle_ai,
    }
    services.sharedindex ++> services.agents.runs { note_queued }
    constants ++> services.assistant.assistant { STATUSES, PRIORITIES }
    services.insights.insights ++> services.assistant.assistant { Snapshot, build_snapshot }
    services.util ++> services.assistant.assistant { now_iso }
    models ++> services.board.board {
        Project,
        Task,
        TaskRow,
        MemberView,
        RepoView,
        RoleView,
        StepView,
        FilterSetView,
        FilterSets,
        GithubConnectionView,
        hydrate_rows,
        project_working,
        default_project,
        categories_of,
        resolve,
        owned,
    }
    services.util ++> services.board.board {
        page_bounds,
        done_cutoff,
        order_working,
        ensure_tallies,
        ensure_arrows,
    }
    services.workspace.workspace ++> services.board.board { workspace_view }
    constants ++> services.filters.filters { FILTER_TABLES, FILTER_SET_PAGES, PRIORITIES }
    models ++> services.filters.filters {
        FilterSet,
        FilterSets,
        filter_set_view,
        filter_sets_box,
        page_filter_sets,
        resolve,
        on_attached,
        owned,
    }
    services.util ++> services.filters.filters { now_iso }
    constants ++> services.flowlines.flowlines {
        STEP_KINDS,
        KIND_COLORS,
        KIND_STATUS,
        STATUS_KIND,
        CARRY_KINDS,
        TRANSITION_TRIGGERS,
        FLOW_LINE_TEMPLATES,
    }
    models ++> services.flowlines.flowlines {
        WorkflowStep,
        WorkflowSteps,
        Task,
        Role,
        StepView,
        TaskPage,
        Project,
        hydrate_rows,
        step_view,
        resolve,
        on_attached,
        owned,
        default_project,
        project_working,
        tasks_on_step,
        tasks_on_steps,
        mismatched_on_step,
        steps_of,
        roles_box,
        steps_box,
        responsibilities_on_step,
        agents_on_step,
        ai_enabled,
    }
    services.agents.runs ++> services.flowlines.flowlines { catalogue_name }
    services.util ++> services.flowlines.flowlines {
        now_iso,
        page_bounds,
        done_cutoff,
        ensure_tallies,
        ensure_arrows,
    }
    models ++> services.github.events { GithubConnection }
    services.github.github ++> services.github.events {
        DRAIN_LIMIT,
        connection_of,
        not_connected,
        drain_deliveries,
    }
    services.github.util ++> services.github.events { bot_login }
    services.sharedindex ++> services.github.events {
        root_for_installation,
        enqueue_delivery,
        touch_installation,
    }
    services.util ++> services.github.events { now_iso }
    constants ++> services.github.github { STATUSES, MERGE_SUGGEST_STATUSES }
    models ++> services.github.github {
        Project,
        Member,
        Repo,
        Task,
        TaskView,
        WorkflowStep,
        GithubConnection,
        GithubConnectionView,
        GhRepoRow,
        GhIssueRow,
        GhPrRow,
        HasRepo,
        AssignedTo,
        resolve,
        on_attached,
        owned,
        repo_view,
        tasks_by_issue,
        tasks_by_pr,
        tasks_by_pr_link,
        unnumbered_pr_links,
        children_of,
        earliest_synced,
        status_peak,
        count_task,
        task_project,
        seeded_done,
        history_days,
        shift_history,
        members_of,
        steps_of,
    }
    services.agents.runs ++> services.github.github { queue_responsibilities }
    services.github.util ++> services.github.github {
        missing_config,
        install_url,
        new_state,
        installation_token,
        forget_installation,
        valid_full_name,
        gh_request,
        exchange_code,
        user_owns_installation,
        clock,
        acquire_sync_lease,
        sync_step_labels,
        ensure_repo_labels,
        log,
    }
    services.log.log ++> services.github.github { record_task_event, log_imports }
    services.sharedindex ++> services.github.github {
        bind_installation,
        unbind_installation,
        root_for_installation,
        installation_seen_at,
        pending_deliveries,
        mark_delivered,
        purge_deliveries,
        read_repo_list,
        store_repo_list,
    }
    services.tasks.tasks ++> services.github.github { find_task, status_for_step, follow_trigger }
    services.util ++> services.github.github {
        now_iso,
        minutes_since,
        clean_tags,
        shift_day,
        today_iso,
    }
    models ++> services.github.schedule { GithubConnection }
    services.github.github ++> services.github.schedule {
        SyncGithub,
        SYNC_LEASE_SECONDS,
        connection_of,
    }
    services.github.util ++> services.github.schedule {
        acquire_sync_lease,
        release_sync_lease,
        lease_owner,
        log,
    }
    services.sharedindex ++> services.github.schedule {
        due_installations,
        note_sync_at,
        release_binding,
        workspace_root,
    }
    services.util ++> services.github.schedule { minutes_since }
    models ++> services.github.util { valid_full_name, Task, Repo, GithubConnection, steps_of }
    services.sharedindex ++> services.github.util { acquire_lease, release_lease }
    services.util ++> services.github.util { ensure_arrows }
    models ++> services.insights.insights {
        Project,
        Task,
        TaskRow,
        TaskTotals,
        LogTotals,
        MemberView,
        TaskNames,
        member_view,
        member_roles,
        task_names,
        rows_from,
        open_tasks,
        done_since,
        projects_of,
        members_of,
        blocked_lines,
    }
    services.log.log ++> services.insights.insights {
        log_totals,
        days_newest_first,
        range_rows,
        range_total,
    }
    services.tasks.tasks ++> services.insights.insights {
        task_totals,
        week_of,
        needs_attention,
        order_attention,
    }
    services.util ++> services.insights.insights {
        now_iso,
        done_day,
        moved_to_done,
        ensure_tallies,
        ensure_history,
    }
    models ++> services.log.log {
        Project,
        Task,
        LogDay,
        LogEntry,
        LogPage,
        LogTotals,
        MemberDays,
        Logs,
        AssignedTo,
        on_attached,
        logs_box,
        days_between,
        day_entries,
        day_task_entries,
        day_import_lines,
        task_entries_between,
        entry_key,
        entry_people,
        note_entry,
    }
    services.util ++> services.log.log { today_iso, shift_day, page_bounds }
    models ++> services.projects.projects {
        Project,
        Projects,
        Member,
        OnProject,
        resolve,
        on_attached,
        owned,
        projects_box,
    }
    services.util ++> services.projects.projects { now_iso }
    models ++> services.roadmap.roadmap {
        Project,
        Task,
        TaskRow,
        WorkflowStep,
        hydrate_rows,
        resolve,
        owned,
        project_open,
        project_done_since,
        done_in_window,
        steps_of,
    }
    services.flowlines.flowlines ++> services.roadmap.roadmap { landing_step }
    services.util ++> services.roadmap.roadmap {
        today_iso,
        shift_day,
        iso_day,
        ensure_tallies,
        done_cutoff,
    }
    models ++> services.roster.roster {
        Project,
        Member,
        Members,
        Repo,
        Task,
        Role,
        Roles,
        Responsibility,
        MemberView,
        RepoView,
        RoleView,
        AssignedTo,
        HasRepo,
        HasRole,
        member_view,
        repo_view,
        role_view,
        resolve,
        on_attached,
        owned,
        valid_full_name,
        steps_of,
        roles_box,
        members_box,
    }
    services.sharedindex ++> services.roster.roster { drop_repo_lists }
    constants ++> services.tasks.history { STATUSES, STATUS_KIND }
    models ++> services.tasks.history {
        Project,
        Projects,
        Member,
        Task,
        AssignedTo,
        WorkflowStep,
        steps_of,
    }
    constants ++> services.tasks.tasks { STATUSES, STATUS_KIND, KIND_STATUS, ACTIVE_STATUSES }
    models ++> services.tasks.tasks {
        Project,
        Projects,
        Member,
        Task,
        TaskView,
        TaskPage,
        TaskTitle,
        TaskTotals,
        WeeklyHistory,
        ProjectTally,
        MemberTally,
        WorkflowStep,
        AssignedTo,
        OnProject,
        HasRole,
        TaskNames,
        task_names,
        hydrate_rows,
        resolve,
        on_attached,
        owned,
        all_tasks,
        all_tasks_in,
        open_tasks,
        done_tasks,
        done_tasks_in,
        done_since,
        done_before,
        done_before_in,
        working_tasks,
        project_tasks_in,
        project_open,
        project_done,
        project_done_in,
        project_done_before,
        project_done_before_in,
        done_since_count,
        project_done_since_count,
        project_working,
        step_column_peak,
        step_column_below,
        step_column_above,
        step_column,
        status_column_peak,
        status_column_below,
        status_column_above,
        status_column,
        task_project,
        count_task,
        tally_totals,
        categories_of,
        note_category,
        forget_category,
        projects_of,
        members_of,
        roles_of,
        steps_of,
        rehome_task,
        week_start,
        CheckItem,
    }
    services.agents.runs ++> services.tasks.tasks { queue_responsibilities }
    services.github.util ++> services.tasks.tasks { sync_issue_state, sync_step_labels }
    services.log.log ++> services.tasks.tasks { record_task_event, sync_task_links }
    services.tasks.history ++> services.tasks.tasks {
        HistoryBase,
        Column,
        QPred,
        SORT_FIELDS,
        board_columns,
        sorted_window,
        column_window,
        parts_count,
    }
    services.util ++> services.tasks.tasks {
        now_iso,
        today_iso,
        shift_day,
        page_bounds,
        clean_tags,
        short_id,
        iso_day,
        done_cutoff,
        order_working,
        done_day,
        moved_to_done,
        ensure_tallies,
        ensure_history,
        ensure_keys,
        ensure_arrows,
    }
    models ++> services.util {
        Task,
        AssignedTo,
        WorkflowSteps,
        WorkflowStep,
        projects_of,
        members_of,
        seeded_done,
        note_category,
        history_days,
        week_start,
    }
    models ++> services.workspace.workspace {
        Project,
        Repo,
        WorkflowSteps,
        MemberView,
        RepoView,
        RoleView,
        StepView,
        FilterSetView,
        GithubConnectionView,
        filter_set_view,
        filter_sets_of,
        member_view,
        repo_view,
        role_view,
        step_view,
        open_run_count,
        ai_enabled,
        responsibilities_on_step,
        agents_on_step,
        projects_of,
        members_of,
        roles_of,
        steps_of,
        Organization,
        OrganizationView,
    }
    services.agents.runs ++> services.workspace.workspace { catalogue_name }
    services.github.github ++> services.workspace.workspace {
        connection_of,
        connection_view,
        ensure_bound,
        LIVE_WINDOW_MINUTES,
    }
    services.util ++> services.workspace.workspace { minutes_since, ensure_tallies, ensure_arrows }
}
