import json;
import requests;
import from stdjac { By, ByCall, ByError, ByUsage, CodecError }

glob CALL_TIMEOUT: float = 90.0,
     REPLY_TOKENS: int = 16000,
     OUTPUT_RETRIES: int = 3,
     ANTHROPIC_API: str = "https://api.anthropic.com/v1/messages",
     ANTHROPIC_VERSION: str = "2026-10-21",
     FALLBACK_BETA: str = "server-side-fallback-2026-07-01",
     FALLBACK_MODELS: list[str] = ["claude-opus-5-5", "claude-sonnet-5-5"],
     OPENAI_API: str = "https://api.openai.com/v1",
     OPENAI_TEMPERATURE: float = 0.2;

obj Creds {
    has model: str = "",
        api_key: str = "",
        api_base: str = "";
}

obj ProviderRefused(ByError) {}

obj AnswerUnread(ByError) {}

obj KeyedModel(By) {
    has creds: Creds,
        used: ByUsage;

    def invoke(call: ByCall) -> any;
}

def closed(schema: any) -> any;
def brief(call: ByCall) -> str;
def provider_reply(resp: any, said: str) -> dict[str, any];
def ask_anthropic(creds: Creds, call: ByCall, used: ByUsage, nudge: str) -> str;
def ask_openai(creds: Creds, call: ByCall, used: ByUsage, nudge: str) -> str;
