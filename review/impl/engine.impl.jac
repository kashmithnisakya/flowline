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

impl review_one(f: dict[str, any], intent: str, guidance: str, creds: Creds) -> FileOutcome {
    path = str(f.get("filename") or "");
    patch = str(f.get("patch") or "");
    used = ByUsage();
    if os.environ.get("FLOWLINE_FAKE_LLM") == "1" {
        return FileOutcome(review=fake_file(path, patch), used=used);
    }
    return FileOutcome(review=review_file(intent, guidance, path, patch, creds, used), used=used);
}

impl severity_rank(f: Finding) -> int {
    return {"blocking": 0, "warning": 1}.get(f.severity, 2);
}

impl model_failure(e: Exception) -> dict[str, any] {
    if isinstance(e, ProviderRefused) {
        return {
            "error": "The model provider refused the review: check the key and the model.",
            "retryable": False,
        };
    }
    if isinstance(e, AnswerUnread) or isinstance(e, CodecError) {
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
    name = "fake" if fake else (model or os.environ.get("LLM_MODEL") or "gpt-4o-mini");
    held = Creds(
        model=name,
        api_key=str(creds.get("api_key") or ""),
        api_base=str(creds.get("api_base") or ""),
    );
    spent = ByUsage();
    kept: list[dict[str, any]] = parts["kept"];
    skipped: list[str] = parts["skipped"];
    findings: list[Finding] = [];
    try {
        with concurrent.futures.ThreadPoolExecutor(max_workers=FILE_WORKERS) as pool {
            jobs = [pool.submit(review_one, f, intent, guidance, held) for f in kept];
            for (f, job) in zip(kept, jobs) {
                done: FileOutcome = job.result();
                spent.add(done.used);
                allowed = added_lines(str(f.get("patch") or ""));
                for item in done.review.findings {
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
            summary = "The fake reviewer read " + str(len(kept)) + " files.";
        } elif findings or skipped {
            merged = summarise_review(intent, findings, skipped, held, spent);
            summary = merged.summary;
            findings = [
                m
                for m in merged.findings
                if any([m.path == x.path and m.line == x.line for x in findings])
            ];
        } else {
            summary = "No problems found in " + str(len(kept)) + " files.";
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
        "skipped": skipped,
        "model": name,
        "tokens_in": spent.input_tokens,
        "tokens_out": spent.output_tokens,
        "cost_usd": spent.cost or 0.0,
    };
}
