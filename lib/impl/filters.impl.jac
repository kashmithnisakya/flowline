impl filterValue(filters: dict[str, str], key: str) -> str {
    if key in filters and filters[key] {
        return filters[key];
    }
    for pair in BOARD_FILTERS {
        if pair[0] == key {
            return pair[1];
        }
    }
    return "";
}

impl trimFilters(picked: dict[str, str]) -> dict[str, str] {
    kept: dict[str, str] = {};
    for pair in BOARD_FILTERS {
        value = picked[pair[0]] if pair[0] in picked else "";
        if value and value != pair[1] {
            kept[pair[0]] = value;
        }
    }
    return kept;
}

impl defaultProject(projects: list[Project]) -> str {
    live = [p for p in projects if p.active];
    live.sort(key=lambda (p: Project) { jid(p); });
    live.sort(key=lambda (p: Project) { p.name.lower(); });
    live.sort(key=lambda (p: Project) { p.created_at });
    return jid(live[0]) if len(live) > 0 else "";
}

impl filterKey(filters: dict[str, str]) -> str {
    parts: list[str] = [];
    for pair in BOARD_FILTERS {
        value = filterValue(filters, pair[0]);
        if value != pair[1] {
            parts.append(pair[0] + "=" + value);
        }
    }
    return "\n".join(parts);
}

impl filterSummary(filters: dict[str, str], members: list[MemberView]) -> str {
    parts: list[str] = [];
    for pair in BOARD_FILTERS {
        key = pair[0];
        value = filterValue(filters, key);
        if value == pair[1] {
            continue;
        }
        if key == "assignee" {
            label = "Removed person";
            for m in members {
                if m.id == value {
                    label = m.name;
                }
            }
            parts.append(label);
        } elif key == "priority" {
            parts.append(value + " priority");
        } elif key == "category" {
            parts.append("Category " + value);
        } elif key == "tag" {
            parts.append("Tag " + value);
        } elif key == "estimate" {
            parts.append("Estimated" if value == "yes" else "Unestimated");
        } elif key == "done" {
            parts.append("Done hidden");
        }
    }
    return " · ".join(parts);
}

impl readBoardFilters -> dict[str, any] {
    empty: dict[str, any] = {"ok": False, "filters": {}, "set": "", "name": ""};
    try {
        raw = localStorage.getItem(BOARD_FILTERS_KEY) or "";
        if not raw {
            return empty;
        }
        kept: any = JSON.parse(raw);
        return {
            "ok": True,
            "filters": trimFilters(kept["filters"] or {}),
            "set": str(kept["set"] or ""),
            "name": str(kept["name"] or ""),
        };
    } except Exception as e {
        return empty;
    }
}

impl keepBoardFilters(filters: dict[str, str], setId: str, name: str) {
    try {
        localStorage.setItem(
            BOARD_FILTERS_KEY, JSON.stringify({"filters": filters, "set": setId, "name": name})
        );
    } except Exception as e {
        return;
    }
}
