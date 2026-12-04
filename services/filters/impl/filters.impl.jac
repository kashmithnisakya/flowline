impl clean_filters(page: str, raw: dict[str, str]) -> dict[str, str] {
    out: dict[str, str] = {};
    if page not in FILTER_TABLES {
        return out;
    }
    for pair in FILTER_TABLES[page] {
        key = pair[0];
        value = str(raw[key] or "").strip()[:FILTER_VALUE_MAX] if key in raw else "";
        if not value or value == pair[1] {
            continue;
        }
        if key in FILTER_CHOICES and value not in FILTER_CHOICES[key] {
            continue;
        }
        out[key] = value;
    }
    return out;
}

impl refusal(error: str, message: str) -> dict[str, any] {
    return {"ok": False, "error": error, "message": message};
}

impl name_taken(sets: list[FilterSet], name: str, except_id: str) -> bool {
    wanted = name.lower();
    for s in sets {
        if jid(s) != except_id and s.name.lower() == wanted {
            return True;
        }
    }
    return False;
}

impl SetBoardFilters.start with Root entry {
    visit filter_sets_box(here);
}

impl SetBoardFilters.keep with FilterSets entry {
    came_from = "";
    picked = resolve(self.set_id);
    if isinstance(picked, FilterSet) and owned(root, picked) and picked.page == "board" {
        came_from = self.set_id;
    }
    kept = clean_filters("board", self.filters);
    here.board = kept;
    here.board_set = came_from;
    here.board_at = now_iso();
    report {"ok": True, "filters": kept, "set_id": came_from};
    disengage;
}

impl SaveFilterSet.start with Root entry {
    self.name = " ".join(self.name.split())[:FILTER_NAME_MAX];
    if not self.name {
        report refusal("invalid", "Give the filters a name.");
        disengage;
    }
    if self.set_id {
        target = resolve(self.set_id);
        if isinstance(target, FilterSet) and owned(here, target) {
            chosen: FilterSet = target;
            visit [chosen];
        } else {
            report refusal("not_found", "Unknown filter set.");
        }
    } elif self.page not in FILTER_SET_PAGES {
        report refusal("invalid", "Unknown page.");
    } else {
        visit filter_sets_box(here);
    }
}

impl SaveFilterSet.create with FilterSets entry {
    kept = clean_filters(self.page, self.filters);
    siblings = page_filter_sets(root, self.page);
    if not kept {
        report refusal("empty", "Pick at least one filter to save.");
    } elif name_taken(siblings, self.name, "") {
        report refusal("duplicate", "A saved set already has that name.");
    } elif len(siblings) >= FILTER_SET_MAX {
        report refusal("full", "This page holds " + str(FILTER_SET_MAX) + " saved sets at most.");
    } else {
        stamp = now_iso();
        fresh = here ++> FilterSet(
            name=self.name, page=self.page, filters=kept, created_at=stamp, updated_at=stamp
        );
        on_attached(root, fresh);
        report {"ok": True, "set": encode(filter_set_view(fresh))};
    }
    disengage;
}

impl SaveFilterSet.update with FilterSet entry {
    kept = clean_filters(here.page, self.filters);
    if not kept {
        report refusal("empty", "Pick at least one filter to save.");
    } elif name_taken(page_filter_sets(root, here.page), self.name, jid(here)) {
        report refusal("duplicate", "A saved set already has that name.");
    } else {
        here.name = self.name;
        here.filters = kept;
        here.updated_at = now_iso();
        report {"ok": True, "set": encode(filter_set_view(here))};
    }
    disengage;
}

impl DeleteFilterSet.start with Root entry {
    target = resolve(self.set_id);
    if isinstance(target, FilterSet) and owned(here, target) {
        chosen: FilterSet = target;
        visit [chosen];
    } else {
        report refusal("not_found", "Unknown filter set.");
    }
}

impl DeleteFilterSet.remove with FilterSet entry {
    gone = jid(here);
    for box in [root --> [?:FilterSets]] {
        if box.board_set == gone {
            box.board_set = "";
        }
    }
    doomed = here;
    del doomed;
    report {"ok": True, "deleted": gone};
    disengage;
}
