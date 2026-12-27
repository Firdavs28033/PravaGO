from __future__ import annotations

from dataclasses import dataclass
from typing import Any, Protocol


@dataclass(frozen=True)
class LLMRequest:
    system: str  # trusted instructions only, never user text
    user: str  # delimited data: question, rules, learner message
    schema: dict[str, Any]
    max_output_tokens: int


@dataclass(frozen=True)
class LLMResult:
    data: Any
    model_id: str
    input_tokens: int = 0
    output_tokens: int = 0


class ProviderError(Exception):
    """A failed call. ``code`` is safe to log; the tokens are what the
    provider billed for the failed answer, if anything."""

    def __init__(self, code: str, *, input_tokens: int = 0, output_tokens: int = 0):
        self.code = code
        self.input_tokens = input_tokens
        self.output_tokens = output_tokens
        super().__init__(code)


class LLMProvider(Protocol):
    name: str
    model_id: str
    # US dollars per million tokens (= micro-dollars per token).
    input_price: float
    output_price: float
    # Billed attempts one call can make (first try + automatic retries).
    max_attempts: int

    def generate_structured(self, request: LLMRequest) -> LLMResult: ...
