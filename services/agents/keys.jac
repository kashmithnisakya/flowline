import os;
import base64;
import hashlib;
import logging;
import ipaddress;
import requests;
import from urllib.parse { urlparse }
import from cryptography.fernet { Fernet }

glob log: logging.Logger = logging.getLogger("flowline.keys"),
     KEY_MIN: int = 8,
     KEY_MAX: int = 400,
     TOKENS_MIN: int = 1000,
     TOKENS_MAX: int = 50000000,
     TEST_SECONDS: int = 8;

def refusal(error: str, message: str) -> dict[str, any];

def provider_info(key: str) -> dict[str, any];

def secrets_ready -> bool;

def sealer -> any;

def seal(text: str) -> str;
def unseal(token: str) -> str;
def base_problem(url: str) -> str;

def is_connected(p: AiProvider) -> bool;

def rows_by_key(holder: Root) -> dict[str, AiProvider];

def read_keys(holder: Root) -> AiKeys;
def provider_credentials(holder: Root, model: str) -> dict[str, any];

def tokens_today(holder: Root) -> int;
def tokens_left(holder: Root) -> bool;

def note_tokens(holder: Root, count: int);

walker:prot ListAiKeys {
    has reports: list[AiKeys] = [];

    can start with Root entry;
}

walker:prot SaveProviderKey {
    has provider: str = "",
        api_key: str = "",
        base_url: str = "",
        custom_model: str = "",
        reports: list[dict[str, any]] = [];

    can start with Root entry;

    can save with AiProviders entry;
}

walker:prot RemoveProviderKey {
    has provider: str = "",
        reports: list[dict[str, any]] = [];

    can start with Root entry;

    can remove with AiProviders entry;
}

walker:prot TestProvider {
    has provider: str = "",
        reports: list[dict[str, any]] = [];

    can start with Root entry;
}

walker:prot SaveAiLimits {
    has default_model: str = "",
        daily_tokens: int = 500000,
        reports: list[dict[str, any]] = [];

    can start with Root entry;

    can save with AiProviders entry;
}
