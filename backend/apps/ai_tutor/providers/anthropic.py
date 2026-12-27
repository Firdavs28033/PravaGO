"""Claude adapter (official SDK, structured outputs).

Not active until the PO approves the spend (docs/BUDGET.md, B4) and an API
key is put in the secret manager.
"""

from __future__ import annotations

import json
from functools import lru_cache
from typing import Any

import anthropic
from django.conf import settings

from .base import LLMRequest, LLMResult, ProviderError

# US dollars per million tokens (input, output), checked 2026-12-27. Only
# models listed here can be configured, so every call has a known price.
PRICES = {
    "claude-haiku-5-5": (0.10, 0.50),
    "claude-sonnet-5-6": (2.00, 10.00),
    "claude-opus-5-6": (4.00, 20.00),
}
_RETRIES = 1


@lru_cache(maxsize=1)
def _client(api_key: str, timeout: float) -> anthropic.Anthropic:
    return anthropic.Anthropic(api_key=api_key, timeout=timeout, max_retries=_RETRIES)


class AnthropicProvider:
    name = "anthropic"
    max_attempts = _RETRIES + 1

    def __init__(self, client: Any = None):
        self.model_id = settings.AI_MODEL
        self.input_price, self.output_price = PRICES[self.model_id]
        self._api = client or _client(settings.ANTHROPIC_API_KEY, settings.AI_TIMEOUT_S)

    def generate_structured(self, request: LLMRequest) -> LLMResult:
        try:
            r = self._api.messages.create(
                model=self.model_id,
                max_tokens=request.max_output_tokens,
                system=request.system,
                messages=[{"role": "user", "content": request.user}],
                output_config={
                    "effort": settings.AI_EFFORT,
                    "format": {"type": "json_schema", "schema": request.schema},
                },
            )
        except anthropic.RateLimitError as exc:
            raise ProviderError("rate_limited") from exc
        except anthropic.APITimeoutError as exc:
            raise ProviderError("timeout") from exc
        except anthropic.APIConnectionError as exc:
            raise ProviderError("connection") from exc
        except anthropic.APIStatusError as exc:
            raise ProviderError(f"http_{exc.status_code}") from exc
        usage = {
            "input_tokens": r.usage.input_tokens
            + (r.usage.cache_creation_input_tokens or 0)
            + (r.usage.cache_read_input_tokens or 0),
            "output_tokens": r.usage.output_tokens,
        }
        if r.stop_reason != "end_turn":  # refusal, max_tokens, schema failure …
            raise ProviderError(str(r.stop_reason)[:40], **usage)
        texts = [b.text for b in r.content if b.type == "text"]
        try:
            data = json.loads(texts[-1])
        except (IndexError, ValueError) as exc:
            raise ProviderError("invalid_json", **usage) from exc
        return LLMResult(data=data, model_id=r.model, **usage)
