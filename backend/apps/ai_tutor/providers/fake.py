"""Development and test provider: no network, no cost, obviously synthetic."""

from __future__ import annotations

from collections.abc import Callable
from typing import Any, ClassVar

from .base import LLMRequest, LLMResult

TEXT = "[SYNTHETIC] Sinov javobi: AI provayderi ulanmagan."


class FakeProvider:
    name = "fake"
    model_id = "fake-1"
    input_price = 0.0
    output_price = 0.0
    max_attempts = 1

    calls: ClassVar[list[LLMRequest]] = []
    # Tests replace the answer: called with (request, default_answer).
    script: ClassVar[Callable[[LLMRequest, dict], Any] | None] = None

    @classmethod
    def reset(cls) -> None:
        cls.calls.clear()
        cls.script = None

    @staticmethod
    def _default(schema: dict[str, Any]) -> dict[str, Any]:
        props = schema["properties"]
        out: dict[str, Any] = {}
        for name, spec in props.items():
            if name == "citations":
                out[name] = [spec["items"]["enum"][0]]
            elif name == "per_option":
                ids = spec["items"]["properties"]["option"]["enum"]
                out[name] = [{"option": i, "reason": f"{TEXT} ({i})"} for i in ids]
            elif spec.get("type") == "boolean":
                out[name] = False
            else:
                out[name] = TEXT
        return out

    def generate_structured(self, request: LLMRequest) -> LLMResult:
        type(self).calls.append(request)
        data: Any = self._default(request.schema)
        if type(self).script is not None:
            data = type(self).script(request, data)
        return LLMResult(data=data, model_id=self.model_id, input_tokens=100, output_tokens=50)
