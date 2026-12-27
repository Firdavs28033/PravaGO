"""Claude adapter against a local HTTP double (no network, no key, no cost)."""

import json

import anthropic
import httpx2
import pytest

from apps.ai_tutor.providers import LLMRequest, ProviderError
from apps.ai_tutor.providers.anthropic import AnthropicProvider

REQ = LLMRequest("sys", "<data>{}</data>", {"type": "object"}, 6000)


@pytest.fixture
def make(settings):
    settings.AI_MODEL = "claude-haiku-5-5"
    settings.AI_EFFORT = "low"

    def _make(status=200, *, text='{"a": 1}', stop="end_turn", exc=None):
        seen = []

        def handler(request):
            seen.append(json.loads(request.content))
            if exc is not None:
                raise exc
            if status != 200:
                err = {"type": "error", "error": {"type": "x", "message": "m"}}
                return httpx2.Response(status, json=err)
            return httpx2.Response(
                200,
                json={
                    "id": "msg_1",
                    "type": "message",
                    "role": "assistant",
                    "model": "claude-haiku-5-5",
                    "content": [{"type": "text", "text": text}] if text else [],
                    "stop_reason": stop,
                    "stop_sequence": None,
                    "usage": {"input_tokens": 11, "output_tokens": 7},
                },
            )

        client = anthropic.Anthropic(
            api_key="test",
            max_retries=0,
            http_client=anthropic.DefaultHttpxClient(transport=httpx2.MockTransport(handler)),
        )
        return AnthropicProvider(client), seen

    return _make


def test_request_shape_and_usage(make):
    provider, seen = make()
    r = provider.generate_structured(REQ)
    assert (r.data, r.input_tokens, r.output_tokens) == ({"a": 1}, 11, 7)
    [body] = seen
    assert body["model"] == "claude-haiku-5-5" and body["max_tokens"] == 6000
    assert body["system"] == "sys"
    assert body["messages"] == [{"role": "user", "content": "<data>{}</data>"}]
    assert body["output_config"]["format"] == {"type": "json_schema", "schema": {"type": "object"}}
    assert not {"temperature", "metadata", "user"} & set(body)  # nothing about the learner


@pytest.mark.parametrize("stop", ["max_tokens", "refusal", "schema_enforcement_failed"])
def test_unusable_stop_reasons_are_errors_with_billed_tokens(make, stop):
    with pytest.raises(ProviderError) as e:
        make(stop=stop)[0].generate_structured(REQ)
    assert (e.value.code, e.value.input_tokens, e.value.output_tokens) == (stop, 11, 7)


@pytest.mark.parametrize(
    "kwargs,code",
    [
        ({"status": 429}, "rate_limited"),
        ({"status": 529}, "http_529"),
        ({"status": 401}, "http_401"),
        ({"text": "not json"}, "invalid_json"),
        ({"text": ""}, "invalid_json"),
        ({"exc": httpx2.ConnectError("x")}, "connection"),
        ({"exc": httpx2.ReadTimeout("x")}, "timeout"),
    ],
)
def test_failures_become_provider_errors(make, kwargs, code):
    with pytest.raises(ProviderError) as e:
        make(**kwargs)[0].generate_structured(REQ)
    assert e.value.code == code
