impl slot -> dict[str, any] {
    return _slots.setdefault(threading.get_ident(), {"model": "", "usage": None, "models": {}});
}

impl reviewer -> any {
    mine = slot();
    name = str(mine["model"] or os.environ.get("LLM_MODEL") or "gpt-4o-mini");
    held = str(mine.get("api_key") or "");
    if held {
        return Model(model_name=name, api_key=held, api_base=str(mine.get("api_base") or ""));
    }
    if name not in mine["models"] {
        mine["models"][name] = Model(model_name=name);
    }
    return mine["models"][name];
}

impl note_usage(record: dict[str, any]) {
    bucket: any = slot()["usage"];
    if bucket is None {
        return;
    }
    total = (record.get("tokens") or {}).get("total") or {};
    with bucket["lock"] {
        bucket["in"] = bucket["in"] + int(total.get("prompt_tokens") or 0);
        bucket["out"] = bucket["out"] + int(total.get("completion_tokens") or 0);
        bucket["cost"] = bucket["cost"] + float(total.get("cost") or 0.0);
    }
}

impl hook_usage {
    if not _hooked {
        _hooked.append(True);
        register_agent_callback(note_usage);
        litellm.request_timeout = CALL_TIMEOUT;
    }
}

impl added_lines(patch: str) -> list[int] {
    out: list[int] = [];
    line = 0;
    for raw in patch.split("\n") {
        hunk = re.match(r"^@@ -\d+(?:,\d+)? \+(\d+)(?:,\d+)? @@", raw);
        if hunk {
            line = int(hunk.group(1));
            continue;
        }
        if raw.startswith("+") and not raw.startswith("+++") {
            out.append(line);
            line += 1;
        } elif raw.startswith("-") and not raw.startswith("---") {
            continue;
        } elif line {
            line += 1;
        }
    }
    return out;
}

impl skip_reason(f: dict[str, any]) -> str {
    name = str(f.get("filename") or "");
    base = name.split("/")[-1];
    if f.get("status") == "removed" {
        return "removed";
    }
    if not f.get("patch") {
        return "binary or too large to diff";
    }
    if base in SKIP_NAMES or any([name.endswith(e) for e in SKIP_ENDS]) {
        return "lock or generated file";
    }
    if any([p in "/" + name for p in SKIP_PARTS]) {
        return "vendored or built output";
    }
    return "";
}

impl collect_files(token: str, repo: str, pr_number: int) -> dict[str, any] {
    files: list[dict[str, any]] = [];
    for page in range(1, 4) {
        res = gh(
            token,
            "GET",
            "/repos/" + repo + "/pulls/" + str(pr_number) + "/files",
            {"per_page": 100, "page": page},
        );
        if not res["ok"] {
            return res;
        }
        batch: list[dict[str, any]] = res["data"] or [];
        files.extend(batch);
        if len(batch) < 100 {
            break;
        }
    }
    return {"ok": True, "files": files};
}

impl trim(files: list[dict[str, any]]) -> dict[str, any] {
    kept: list[dict[str, any]] = [];
    skipped: list[str] = [];
    lines = 0;
    for f in files {
        name = str(f.get("filename") or "");
        why = skip_reason(f);
        if why {
            skipped.append(name + " (" + why + ")");
            continue;
        }
        size = int(f.get("additions") or 0) + int(f.get("deletions") or 0);
        if len(kept) >= AGENT_LIMITS["max_files"]
            or lines + size > AGENT_LIMITS["max_changed_lines"]
        {
            skipped.append(name + " (over the review budget)");
            continue;
        }
        kept.append(f);
        lines += size;
    }
    return {"kept": kept, "skipped": skipped};
}

impl fake_file(path: str, patch: str) -> FileReview {
    found: list[Finding] = [];
    lines = added_lines(patch);
    pos = 0;
    for raw in patch.split("\n") {
        if raw.startswith("+") and not raw.startswith("+++") {
            if "BUG" in raw {
                found.append(
                    Finding(
                        path=path,
                        line=lines[pos],
                        severity="blocking",
                        title="A bug is marked here.",
                        body="The line says BUG.",
                    ),
                );
            } elif "TODO" in raw {
                found.append(
                    Finding(
                        path=path,
                        line=lines[pos],
                        severity="warning",
                        title="Unfinished work.",
                        body="The line says TODO.",
                    ),
                );
            }
            pos += 1;
        }
    }
    return FileReview(findings=found, risk="low");
}

impl review_one(
    f: dict[str, any],
    intent: str,
    guidance: str,
    model: str,
    bucket: dict[str, any],
    creds: dict[str, str],
) -> FileReview {
    path = str(f.get("filename") or "");
    patch = str(f.get("patch") or "");
    if os.environ.get("FLOWLINE_FAKE_LLM") == "1" {
        return fake_file(path, patch);
    }
    slot()["model"] = model;
    slot()["usage"] = bucket;
    slot()["api_key"] = creds["api_key"];
    slot()["api_base"] = creds["api_base"];
    try {
        return review_file(intent, guidance, path, patch);
    } finally {
        slot()["usage"] = None;
        slot()["api_key"] = "";
        slot()["api_base"] = "";
    }
}

impl severity_rank(f: Finding) -> int {
    return {"blocking": 0, "warning": 1}.get(f.severity, 2);
}

impl model_failure(e: Exception) -> dict[str, any] {
    if isinstance(e, AuthenticationError)
        or isinstance(e, ModelNotFoundError)
        or isinstance(e, ConfigurationError)
    {
        return {
            "error": "The model provider refused the review: check the key and the model.",
            "retryable": False,
        };
    }
    if isinstance(e, OutputConversionError) {
        return {"error": "The model's answer could not be read.", "retryable": False};
    }
    return {"error": "The model did not answer: " + type(e).__name__ + ".", "retryable": True};
}

impl run_review(
    token: str,
    repo: str,
    pr_number: int,
    intent: str,
    guidance: str,
    model: str,
    creds: dict[str, str],
) -> dict[str, any] {
    got = collect_files(token, repo, pr_number);
    if not got["ok"] {
        return {"ok": False, "error": got["error"], "retryable": got["retryable"]};
    }
    parts = trim(got["files"]);
    fake = os.environ.get("FLOWLINE_FAKE_LLM") == "1";
    hook_usage();
    name = "fake" if fake else (model or os.environ.get("LLM_MODEL") or "gpt-4o-mini");
    bucket: dict[str, any] = {"in": 0, "out": 0, "cost": 0.0, "lock": threading.Lock()};
    findings: list[Finding] = [];
    try {
        with concurrent.futures.ThreadPoolExecutor(max_workers=FILE_WORKERS) as pool {
            jobs = [
                pool.submit(review_one, f, intent, guidance, model, bucket, creds)
                for f in parts["kept"]
            ];
            for (f, job) in zip(parts["kept"], jobs) {
                allowed = added_lines(str(f.get("patch") or ""));
                for item in job.result().findings {
                    if item.line in allowed {
                        item.path = str(f.get("filename") or "");
                        findings.append(item);
                    }
                }
            }
        }
        findings.sort(key=severity_rank);
        summary = "";
        if fake {
            summary = "The fake reviewer read " + str(len(parts["kept"])) + " files.";
        } elif findings or parts["skipped"] {
            slot()["model"] = model;
            slot()["usage"] = bucket;
            slot()["api_key"] = creds["api_key"];
            slot()["api_base"] = creds["api_base"];
            try {
                merged = summarise_review(intent, findings, parts["skipped"]);
            } finally {
                slot()["usage"] = None;
                slot()["api_key"] = "";
                slot()["api_base"] = "";
            }
            summary = merged.summary;
            findings = [
                m
                for m in merged.findings
                if any([m.path == x.path and m.line == x.line for x in findings])
            ];
        } else {
            summary = "No problems found in " + str(len(parts["kept"])) + " files.";
        }
    } except Exception as e {
        failure = model_failure(e);
        return {"ok": False, "error": failure["error"], "retryable": failure["retryable"]};
    }
    findings = findings[:AGENT_LIMITS["max_comments"]];
    return {
        "ok": True,
        "summary": summary,
        "findings": findings,
        "skipped": parts["skipped"],
        "model": name,
        "tokens_in": bucket["in"],
        "tokens_out": bucket["out"],
        "cost_usd": bucket["cost"],
    };
}
