impl interval_seconds -> int {
    raw = os.environ.get("FLOWLINE_SYNC_INTERVAL_SECONDS") or "";
    seconds = 300;
    if raw {
        try {
            seconds = int(raw);
        } except Exception {
            seconds = 300;
        }
    }
    return seconds if seconds >= 10 else 10;
}

impl max_workspaces -> int {
    raw = os.environ.get("FLOWLINE_SYNC_MAX_WORKSPACES") or "";
    wanted = 20;
    if raw {
        try {
            wanted = int(raw);
        } except Exception {
            wanted = 20;
        }
    }
    return wanted if wanted > 0 else 0;
}

impl drop_dead_binding(installation_id: int, root_jid: str, why: str) {
    if release_binding(installation_id, root_jid) {
        log.info("github sync: installation " + str(installation_id) + " unbound: " + why);
    }
}

impl sync_workspace(root_jid: str, installation_id: int) {
    where = "github sync: installation " + str(installation_id);
    holder = workspace_root(root_jid);
    if holder is None {
        drop_dead_binding(installation_id, root_jid, "its workspace no longer exists");
        return;
    }
    try {
        c = connection_of(holder);
        if not isinstance(c, GithubConnection) or c.installation_id != installation_id {
            drop_dead_binding(installation_id, root_jid, "the workspace no longer holds it");
            return;
        }
        was = c.last_sync_at;
        w = holder spawn SyncGithub(auto=True);
        commit();
        summary: dict[str, any] = w.reports[0] if w.reports else {};
        on_cooldown = str(summary.get("last_sync_at") or "") == was;
        if not summary.get("ok") {
            log.warning(where + " skipped: " + str(summary.get("error") or "no report"));
        } elif summary.get("failure") {
            log.warning(where + " failed: " + str(summary.get("failure")));
        } else {
            log.info(
                where
                    + ": drained "
                    + str(summary.get("drained") or 0)
                    + ", added "
                    + str(summary.get("auto_added") or 0)
                    + ", moved "
                    + str(summary.get("auto_done") or 0)
                    + ", refreshed "
                    + str(summary.get("refreshed") or 0)
                    + ", scanned "
                    + str(summary.get("scanned") or 0)
                    + " in "
                    + str(summary.get("pages") or 0)
                    + " pages, lists "
                    + str(summary.get("lists") or 0)
                    + (", more pending" if summary.get("has_more") else "")
                    + (
                        (", on cooldown (" + str(summary.get("cooldown_minutes") or 0) + " min)")
                            if on_cooldown
                            else ""
                    ),
            );
        }
    } except Exception as e {
        log.warning(where + " raised " + type(e).__name__ + ": " + str(e));
    }
}

impl sync_connected_workspaces {
    now = time.monotonic();
    if last_pass > 0.0 and now - last_pass < float(SYNC_INTERVAL_SECONDS) {
        return;
    }
    if syncing is not None and syncing.is_alive() {
        return;
    }
    last_pass = now;
    syncing = threading.Thread(target=sync_due_workspaces, name="github-sync", daemon=True);
    syncing.start();
}

impl sync_due_workspaces {
    owner = lease_owner();
    due = due_installations(SYNC_MAX_WORKSPACES);
    for row in due {
        root_jid = str(row["root_jid"]);
        installation_id = int(row["installation_id"]);
        if not root_jid {
            continue;
        }
        if minutes_since(str(row["bound_at"])) * 60.0 < SYNC_INTERVAL_SECONDS {
            continue;
        }
        if not acquire_sync_lease(root_jid, owner, SYNC_LEASE_SECONDS) {
            log.info(
                "github sync: installation "
                    + str(installation_id)
                    + " is leased elsewhere, skipped",
            );
            note_sync_at(installation_id);
            continue;
        }
        try {
            sync_workspace(root_jid, installation_id);
        } finally {
            note_sync_at(installation_id);
            release_sync_lease(root_jid, owner);
        }
    }
    if SYNC_MAX_WORKSPACES > 0 and len(due) >= SYNC_MAX_WORKSPACES {
        log.info(
            "github sync: took "
                + str(len(due))
                + " workspaces this tick, the oldest first; the rest follow",
        );
    }
}
