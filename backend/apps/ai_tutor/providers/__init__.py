"""Provider-independent LLM gateway (decision D-08)."""

from django.conf import settings

from .base import LLMProvider, LLMRequest, LLMResult, ProviderError

__all__ = ["LLMProvider", "LLMRequest", "LLMResult", "ProviderError", "get_provider"]


def get_provider() -> LLMProvider | None:
    """The configured provider, or None while AI generation is switched off."""
    match settings.AI_PROVIDER:
        case "anthropic":
            from .anthropic import AnthropicProvider

            return AnthropicProvider()
        case "fake":
            from .fake import FakeProvider

            return FakeProvider()
        case _:
            return None
