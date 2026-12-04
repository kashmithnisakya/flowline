impl cn(*inputs: any) -> str {
    return twMerge(clsx(inputs));
}

impl fmtEstimate(n: float) -> str {
    whole = int(n);
    if float(whole) == n {
        return str(whole);
    }
    return str(n);
}

impl parseEstimate(raw: str) -> float {
    s = raw.strip();
    if not s {
        return 0.0;
    }
    try {
        val = float(s);
    } except Exception {
        return 0.0;
    }
    return val if val > 0.0 else 0.0;
}

impl normalizeRepoInput(raw: str) -> str {
    cleaned = raw.strip();
    cleaned = cleaned.replace("https://github.com/", "");
    cleaned = cleaned.replace("http://github.com/", "");
    cleaned = cleaned.replace("git@github.com:", "");
    cleaned = cleaned.replace("www.github.com/", "");
    if cleaned.endswith(".git") {
        cleaned = cleaned[:-4];
    }
    cleaned = cleaned.strip("/");
    parts = [p for p in cleaned.split("/") if p];
    if len(parts) >= 2 {
        return parts[0] + "/" + parts[1];
    }
    return cleaned;
}
