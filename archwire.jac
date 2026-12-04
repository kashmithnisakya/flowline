graph layers {
    layer all { *; }
}

graph spaces {
    space api: native { models | constants | services.* | review.*; }

    app flowline { run api; }
}

graph import {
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
