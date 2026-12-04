impl KeysPanel -> JsxElement {
    has view: AiKeys | None = None,
        busy: bool = False;

    async can with entry {
        await load();
    }

    async def load {
        try {
            result = await (root spawn ListAiKeys());
            view = result.reports[0] if result.reports else None;
        } except Exception as e {
            toast.error("Could not load the model keys");
        }
    }
    async def saveKey(provider: str, key: str, base: str, model: str) {
        busy = True;
        try {
            result = await (
                root spawn SaveProviderKey(
                    provider=provider, api_key=key, base_url=base, custom_model=model
                )
            );
            answer: any = result.reports[0] if result.reports else None;
            if answer and answer["ok"] {
                toast.success("Key saved. It will not be shown again.");
            } else {
                toast.error(answer["message"] if answer else "Could not save that key");
            }
            await load();
        } except Exception as e {
            toast.error("Could not save that key");
        }
        busy = False;
    }
    async def probe(provider: str) {
        busy = True;
        try {
            result = await (root spawn TestProvider(provider=provider));
            answer: any = result.reports[0] if result.reports else None;
            if answer and answer["ok"] {
                toast.success("The provider answered");
            } else {
                toast.error(answer["message"] if answer else "Could not reach the provider");
            }
            await load();
        } except Exception as e {
            toast.error("Could not test that key");
        }
        busy = False;
    }
    async def remove(provider: str) {
        busy = True;
        try {
            await (root spawn RemoveProviderKey(provider=provider));
            forgetWorkspace();
            toast.success("Key removed. Agents using it are off.");
            await load();
        } except Exception as e {
            toast.error("Could not remove that key");
        }
        busy = False;
    }
    async def saveLimits(model: str, tokens: int) {
        busy = True;
        try {
            result = await (root spawn SaveAiLimits(default_model=model, daily_tokens=tokens));
            answer: any = result.reports[0] if result.reports else None;
            if answer and answer["ok"] {
                toast.success("Saved");
            } else {
                toast.error(answer["message"] if answer else "Could not save the limits");
            }
            await load();
        } except Exception as e {
            toast.error("Could not save the limits");
        }
        busy = False;
    }

    if view is None {
        return <Skeleton className="h-64 w-full" />;
    }
    return <div className="flex max-w-[860px] flex-col gap-3">
        <p className="text-sm text-muted-foreground">
                Agents use your own provider account. Flowline never runs them on its key, and your provider bills you directly. A key is sealed before it is stored and is never shown again.
            </p>
        {
            if not view.secrets_ready {
                <p
                    key="nosecrets"
                    className="rounded-md border border-dashed border-ai bg-ai-wash p-3 text-sm"
                >
                    This server cannot store keys yet. Ask whoever runs it to set FLOWLINE_SECRETS_KEY.
                </p>
            }
        }
        {
            for p in view.providers {
                <ProviderCard
                    key={p.key + p.key_last}
                    provider={p}
                    secretsReady={view.secrets_ready}
                    busy={busy}
                    onSave={saveKey}
                    onTest={probe}
                    onRemove={remove}
                />
            }
        }
        <LimitsCard
            key={view.default_model + str(view.daily_tokens)}
            models={view.models}
            defaultModel={view.default_model}
            dailyTokens={view.daily_tokens}
            tokensToday={view.tokens_today}
            busy={busy}
            onSave={saveLimits}
        />
    </div>;
}
