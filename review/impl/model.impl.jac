impl KeyedModel.invoke(call: ByCall) -> any {
    if not self.creds.api_key {
        return llm(max_output_retries=OUTPUT_RETRIES).invoke(call);
    }
    decode = call.decode;
    if decode is None {
        raise AnswerUnread(call.name + ": the call has no result type to decode.");
    }
    nudge = "";
    problem = "";
    for attempt in range(OUTPUT_RETRIES + 1) {
        text = ask_anthropic(self.creds, call, self.used, nudge)
            if self.creds.model.startswith("anthropic/")
            else ask_openai(self.creds, call, self.used, nudge);
        try {
            return decode(json.loads(text));
        } except ValueError as e {
            problem = str(e);
        } except CodecError as e {
            problem = str(e);
        }
        nudge = "\n\nYour last answer did not fit: "
            + problem
            + " Answer again with one JSON value that fits the schema.";
    }
    raise AnswerUnread(call.name + ": the model's reply doesn't fit its result: " + problem);
}

impl closed(schema: any) -> any {
    if isinstance(schema, list) {
        return [closed(x) for x in schema];
    }
    if not isinstance(schema, dict) {
        return schema;
    }
    out: dict[str, any] = {};
    for (k, v) in schema.items() {
        out[str(k)] = closed(v);
    }
    if out.get("type") == "object" and "properties" in out {
        out["additionalProperties"] = False;
    }
    return out;
}

impl brief(call: ByCall) -> str {
    lines: list[str] = [call.doc];
    for (name, doc) in call.arg_docs.items() {
        lines.append(name + ": " + doc);
    }
    return "\n".join([x for x in lines if x]);
}

impl provider_reply(resp: any, said: str) -> dict[str, any] {
    status = resp.status_code as int;
    data: any = None;
    try {
        data = resp.json();
    } except Exception {
        data = None;
    }
    if 200 <= status < 300 and isinstance(data, dict) {
        return data;
    }
    if status in [400, 401, 402, 403, 404] {
        raise ProviderRefused(said + " answered " + str(status) + ".");
    }
    raise ByError(said + " answered " + str(status) + ".");
}

impl ask_anthropic(creds: Creds, call: ByCall, used: ByUsage, nudge: str) -> str {
    name = creds.model.split("/", 1)[1];
    headers: dict[str, str] = {
        "x-api-key": creds.api_key,
        "anthropic-version": ANTHROPIC_VERSION,
        "content-type": "application/json",
    };
    body: dict[str, any] = {
        "model": name,
        "max_tokens": REPLY_TOKENS,
        "system": brief(call),
        "messages": [{"role": "user", "content": json.dumps(call.args) + nudge}],
        "output_config": {"format": {"type": "json_schema", "schema": closed(call.result_schema)}},
    };
    if name in FALLBACK_MODELS {
        headers["anthropic-beta"] = FALLBACK_BETA;
        body["fallbacks"] = "default";
    }
    try {
        resp = requests.post(ANTHROPIC_API, headers=headers, json=body, timeout=CALL_TIMEOUT);
    } except Exception as e {
        raise ByError("Anthropic could not be reached: " + type(e).__name__ + ".");
    }
    data = provider_reply(resp, "Anthropic");
    usage: dict[str, any] = data.get("usage") or {};
    used.add(
        ByUsage(
            requests=1,
            input_tokens=int(usage.get("input_tokens") or 0),
            output_tokens=int(usage.get("output_tokens") or 0),
            model=str(data.get("model") or name),
        ),
    );
    stop = str(data.get("stop_reason") or "");
    if stop == "refusal" {
        raise ProviderRefused("The model declined the request.");
    }
    if stop == "max_tokens" {
        raise AnswerUnread(call.name + ": the model's reply was cut off.");
    }
    blocks: list[dict[str, any]] = data.get("content") or [];
    for block in blocks {
        if block.get("type") == "text" {
            return str(block.get("text") or "");
        }
    }
    raise AnswerUnread(call.name + ": the model's reply holds no text.");
}

impl ask_openai(creds: Creds, call: ByCall, used: ByUsage, nudge: str) -> str {
    name = creds.model.split("/", 1)[1] if creds.model.startswith("openai/") else creds.model;
    base = creds.api_base.rstrip("/") or OPENAI_API;
    body: dict[str, any] = {
        "model": name,
        "temperature": OPENAI_TEMPERATURE,
        "messages": [
            {
                "role": "system",
                "content": brief(call)
                    + "\n\n"
                        "Answer with one JSON value that fits this JSON schema, and nothing else:\n"
                    + json.dumps(call.result_schema),
            },
            {"role": "user", "content": json.dumps(call.args) + nudge},
        ],
        "response_format": {"type": "json_object"},
    };
    try {
        resp = requests.post(
            base + "/chat/completions",
            headers={"Authorization": "Bearer " + creds.api_key},
            json=body,
            timeout=CALL_TIMEOUT,
        );
    } except Exception as e {
        raise ByError("The model's provider could not be reached: " + type(e).__name__ + ".");
    }
    data = provider_reply(resp, "The model's provider");
    usage: dict[str, any] = data.get("usage") or {};
    used.add(
        ByUsage(
            requests=1,
            input_tokens=int(usage.get("prompt_tokens") or 0),
            output_tokens=int(usage.get("completion_tokens") or 0),
            model=str(data.get("model") or name),
        ),
    );
    choices: list[dict[str, any]] = data.get("choices") or [];
    if not choices {
        raise AnswerUnread(call.name + ": the model's reply holds no answer.");
    }
    message: dict[str, any] = choices[0].get("message") or {};
    return str(message.get("content") or "");
}
