impl installations_box -> Installations {
    found = [root.shared --> [?:Installations]];
    if found {
        found.sort(key=lambda (b: Installations) -> str { jid(b) });
        return found[0];
    }
    fresh = Installations();
    root.shared ++> fresh;
    return fresh;
}

impl deliveries_box -> Deliveries {
    found = [root.shared --> [?:Deliveries]];
    if found {
        found.sort(key=lambda (b: Deliveries) -> str { jid(b) });
        return found[0];
    }
    fresh = Deliveries();
    root.shared ++> fresh;
    return fresh;
}

impl repo_lists_box -> RepoLists {
    found = [root.shared --> [?:RepoLists]];
    if found {
        found.sort(key=lambda (b: RepoLists) -> str { jid(b) });
        return found[0];
    }
    fresh = RepoLists();
    root.shared ++> fresh;
    return fresh;
}

impl ai_queue_box -> AiQueue {
    found = [root.shared --> [?:AiQueue]];
    if found {
        found.sort(key=lambda (b: AiQueue) -> str { jid(b) });
        return found[0];
    }
    fresh = AiQueue();
    root.shared ++> fresh;
    return fresh;
}

impl leases_box -> Leases {
    found = [root.shared --> [?:Leases]];
    if found {
        found.sort(key=lambda (b: Leases) -> str { jid(b) });
        return found[0];
    }
    fresh = Leases();
    root.shared ++> fresh;
    return fresh;
}

impl workspace_root(root_jid: str) -> Root | None {
    if not root_jid {
        return None;
    }
    found = jobj(root_jid);
    if isinstance(found, Root) {
        return found;
    }
    return None;
}

impl keep_now -> bool {
    try {
        commit();
        return True;
    } except StoreConflict as e {
        index_log.info("shared index: another instance wrote first: " + str(e));
        return False;
    }
}

impl gmt_stamp -> str {
    return time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime());
}

impl utc_stamp -> str {
    now = time.time();
    frac = int((now - int(now)) * 1000000);
    return time.strftime("%Y-%m-%dT%H:%M:%S", time.gmtime(now))
        + "."
        + str(frac).rjust(6, "0")
        + "Z";
}

impl find_installation(installation_id: int) -> Installation | None {
    if installation_id <= 0 {
        return None;
    }
    wanted = installation_id;
    found = [installations_box() --> [?:Installation, installation_id == wanted]];
    return found[0] if found else None;
}

impl bind_installation(installation_id: int, root_jid: str) -> bool {
    if installation_id <= 0 or not root_jid {
        return False;
    }
    held = find_installation(installation_id);
    if held is None {
        installations_box() ++> Installation(
            installation_id=installation_id, root_jid=root_jid, bound_at=gmt_stamp()
        );
    } else {
        held.root_jid = root_jid;
        held.bound_at = gmt_stamp();
        held.webhook_seen_at = "";
        held.synced_at = "";
    }
    return True;
}

impl unbind_installation(installation_id: int) -> bool {
    if installation_id <= 0 {
        return False;
    }
    held = find_installation(installation_id);
    if held is not None {
        del held;
    }
    drop_deliveries(installation_id);
    return True;
}

impl release_binding(installation_id: int, root_jid: str) -> bool {
    if installation_id <= 0 or not root_jid {
        return False;
    }
    held = find_installation(installation_id);
    if held is None or held.root_jid != root_jid {
        return False;
    }
    del held;
    drop_deliveries(installation_id);
    return True;
}

impl root_for_installation(installation_id: int) -> str {
    held = find_installation(installation_id);
    return held.root_jid if held is not None else "";
}

impl due_installations(limit: int = 0) -> list[dict[str, any]] {
    bound = [i for i in [installations_box() --> [?:Installation]] if i.root_jid];
    bound.sort(key=lambda (i: Installation) -> int { i.installation_id });
    bound.sort(key=lambda (i: Installation) -> str { i.synced_at or i.bound_at });
    if limit > 0 {
        bound = bound[:limit];
    }
    found: list[dict[str, any]] = [];
    for i in bound {
        found.append({
            "installation_id": i.installation_id,
            "root_jid": i.root_jid,
            "bound_at": i.bound_at,
            "webhook_seen_at": i.webhook_seen_at,
            "synced_at": i.synced_at,
        });
    }
    return found;
}

impl touch_installation(installation_id: int, seen_at: str) {
    held = find_installation(installation_id);
    if held is not None {
        held.webhook_seen_at = seen_at;
    }
}

impl note_sync_at(installation_id: int) {
    held = find_installation(installation_id);
    if held is not None {
        held.synced_at = gmt_stamp();
    }
}

impl installation_seen_at(installation_id: int) -> str {
    held = find_installation(installation_id);
    return held.webhook_seen_at if held is not None else "";
}

impl enqueue_delivery(installation_id: int, delivery_id: str, payload: dict[str, any]) -> str {
    key = delivery_id or "local-" + secrets.token_hex(12);
    box = deliveries_box();
    if [box --> [?:Delivery, delivery_id == key]] {
        return "duplicate";
    }
    box ++> Delivery(
        delivery_id=key,
        installation_id=installation_id,
        received_at=utc_stamp(),
        payload=json.dumps(payload),
    );
    return "queued";
}

impl pending_deliveries(installation_id: int, limit: int) -> list[dict[str, any]] {
    wanted = installation_id;
    waiting = [
        d
        for d in [deliveries_box() --> [?:Delivery, installation_id == wanted]]
        if not d.applied_at
    ];
    waiting.sort(key=lambda (d: Delivery) -> str { d.delivery_id });
    waiting.sort(key=lambda (d: Delivery) -> str { d.received_at });
    found: list[dict[str, any]] = [];
    for d in waiting[:limit] {
        found.append({
            "id": d.delivery_id,
            "installation_id": str(d.installation_id),
            "received_at": d.received_at,
            "applied_at": d.applied_at,
            "outcome": d.outcome,
            "payload": json.loads(d.payload),
        });
    }
    return found;
}

impl mark_delivered(delivery_id: str, applied_at: str, outcome: str) {
    key = delivery_id;
    for d in [deliveries_box() --> [?:Delivery, delivery_id == key]] {
        d.applied_at = applied_at;
        d.outcome = outcome;
    }
}

impl purge_deliveries(installation_id: int, before: str) {
    wanted = installation_id;
    for d in [deliveries_box() --> [?:Delivery, installation_id == wanted]] {
        if d.applied_at and d.applied_at < before {
            del d;
        }
    }
}

impl drop_deliveries(installation_id: int) {
    wanted = installation_id;
    for d in [deliveries_box() --> [?:Delivery, installation_id == wanted]] {
        del d;
    }
}

impl list_key(repo_id: str, kind: str, state: str) -> str {
    return repo_id + ":" + kind + ":" + state;
}

impl store_repo_list(
    repo_id: str, kind: str, state: str, items: list[dict[str, any]], has_more: bool, synced_at: str
) -> bool {
    wanted = list_key(repo_id, kind, state);
    box = repo_lists_box();
    held = [box --> [?:RepoList, key == wanted]];
    if held {
        held[0].synced_at = synced_at;
        held[0].has_more = has_more;
        held[0].items = json.dumps(items);
    } else {
        box ++> RepoList(
            key=wanted,
            repo_id=repo_id,
            kind=kind,
            state=state,
            synced_at=synced_at,
            has_more=has_more,
            items=json.dumps(items),
        );
    }
    return True;
}

impl read_repo_list(repo_id: str, kind: str, state: str) -> dict[str, any] {
    nothing: dict[str, any] = {};
    if not repo_id {
        return nothing;
    }
    wanted = list_key(repo_id, kind, state);
    held = [repo_lists_box() --> [?:RepoList, key == wanted]];
    if not held {
        return nothing;
    }
    return {
        "repo_id": held[0].repo_id,
        "kind": held[0].kind,
        "state": held[0].state,
        "synced_at": held[0].synced_at,
        "has_more": held[0].has_more,
        "items": json.loads(held[0].items),
    };
}

impl drop_repo_lists(repo_id: str) {
    if not repo_id {
        return;
    }
    wanted = repo_id;
    for held in [repo_lists_box() --> [?:RepoList, repo_id == wanted]] {
        del held;
    }
}

impl note_queued(root_jid: str, stamp: str) {
    wanted = root_jid;
    box = ai_queue_box();
    held = [box --> [?:QueuedWorkspace, root_jid == wanted]];
    if held {
        held[0].queued_at = stamp;
    } else {
        box ++> QueuedWorkspace(root_jid=root_jid, queued_at=stamp);
    }
}

impl queued_workspaces(limit: int) -> list[str] {
    ids = [q.root_jid for q in [ai_queue_box() --> [?:QueuedWorkspace]]];
    ids.sort();
    return ids[:limit];
}

impl drop_queued(root_jid: str) {
    wanted = root_jid;
    for held in [ai_queue_box() --> [?:QueuedWorkspace, root_jid == wanted]] {
        del held;
    }
}

impl acquire_lease(key: str, ttl_seconds: int, owner: str) -> bool {
    if not key or not owner {
        return False;
    }
    wanted = key;
    now = time.time();
    box = leases_box();
    held = [box --> [?:Lease, key == wanted]];
    if held {
        if held[0].owner != owner and held[0].until > now {
            return False;
        }
        held[0].owner = owner;
        held[0].until = now + float(ttl_seconds);
    } else {
        box ++> Lease(key=key, owner=owner, until=now + float(ttl_seconds));
    }
    return keep_now();
}

impl release_lease(key: str, owner: str) {
    wanted = key;
    for held in [leases_box() --> [?:Lease, key == wanted]] {
        if held.owner == owner {
            del held;
        }
    }
    keep_now();
}
