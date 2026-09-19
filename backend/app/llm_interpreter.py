from __future__ import annotations

import json
import os
import socket
from urllib import request
from urllib.error import HTTPError, URLError

from dotenv import load_dotenv

from app.llm_schema import LLMInterpretation


load_dotenv()


class LLMServiceError(RuntimeError):
    """Base error for LLM communication failures."""


class LLMServiceTimeout(LLMServiceError):
    """Raised when the LLM request exceeds the configured timeout."""


class LLMServiceInvalidResponse(LLMServiceError):
    """Raised when the LLM response cannot be validated."""


class LLMInterpreter:
    def __init__(self) -> None:
        self.api_key = os.getenv("OPENAI_API_KEY")
        self.model = os.getenv("OPENAI_MODEL")

        if not self.api_key:
            raise RuntimeError("OPENAI_API_KEY is not configured")

        if not self.model:
            raise RuntimeError("OPENAI_MODEL is not configured")

        timeout_raw = os.getenv(
            "OPENAI_TIMEOUT_SECONDS",
            "20",
        )

        try:
            self.timeout = float(timeout_raw)
        except ValueError as exc:
            raise RuntimeError(
                "OPENAI_TIMEOUT_SECONDS must be a valid number"
            ) from exc

        if self.timeout <= 0:
            raise RuntimeError(
                "OPENAI_TIMEOUT_SECONDS must be greater than zero"
            )

    def interpret(self, text: str) -> LLMInterpretation:
        payload = {
            "model": self.model,
            "input": [
                {
                    "role": "system",
                    "content": (
                        "Interpret the user's memory request.\n\n"
                        "Rules:\n"
                        "- Choose exactly one type: task, list, or reminder.\n"
                        "- A deadline does NOT automatically mean reminder.\n"
                        "- Use task when the user wants to remember or do "
                        "something, including when a deadline is present, "
                        "but no reminder intent is expressed.\n"
                        "- Use reminder when the user explicitly asks to "
                        "be reminded, or expresses a reminder frequency "
                        "such as 'arada bir', 'yaklaştıkça daha sık', "
                        "or 'son hafta her gün'.\n"
                        "- Use list for multiple list items.\n"
                        "- Extract the intended title.\n"
                        "- Extract list items only for list requests.\n"
                        "- Extract the user's natural-language deadline "
                        "phrase into deadline_text.\n"
                        "- Do not calculate or convert dates.\n"
                        "- Preserve the user's temporal expression in "
                        "deadline_text.\n"
                        "- Choose reminder_mode only when reminder intent "
                        "is expressed.\n"
                        "- Use daily_last_week for requests such as "
                        "'son hafta her gün'.\n"
                        "- Use progressive for requests such as "
                        "'yaklaştıkça daha sık'.\n"
                        "- Use occasional for requests such as "
                        "'arada bir'.\n"
                        "- Otherwise use default for a normal reminder."
                    ),
                },
                {
                    "role": "user",
                    "content": text,
                },
            ],
            "text": {
                "format": {
                    "type": "json_schema",
                    "name": "llm_interpretation",
                    "strict": True,
                    "schema": {
                        "type": "object",
                        "additionalProperties": False,
                        "properties": {
                            "title": {
                                "type": "string",
                            },
                            "type": {
                                "type": "string",
                                "enum": [
                                    "task",
                                    "list",
                                    "reminder",
                                ],
                            },
                            "deadline_text": {
                                "type": ["string", "null"],
                            },
                            "list_items": {
                                "type": "array",
                                "items": {
                                    "type": "string",
                                },
                            },
                            "reminder_mode": {
                                "type": ["string", "null"],
                                "enum": [
                                    "default",
                                    "progressive",
                                    "occasional",
                                    "daily_last_week",
                                    None,
                                ],
                            },
                        },
                        "required": [
                            "title",
                            "type",
                            "deadline_text",
                            "list_items",
                            "reminder_mode",
                        ],
                    },
                },
            },
        }

        body = json.dumps(
            payload,
            ensure_ascii=False,
        ).encode("utf-8")

        http_request = request.Request(
            "https://api.openai.com/v1/responses",
            data=body,
            headers={
                "Authorization": f"Bearer {self.api_key}",
                "Content-Type": "application/json",
            },
            method="POST",
        )

        try:
            with request.urlopen(
                http_request,
                timeout=self.timeout,
            ) as response:
                raw_body = response.read().decode("utf-8")

        except HTTPError as exc:
            error_message = "OpenAI request failed"

            try:
                error_body = exc.read().decode("utf-8")
                error_json = json.loads(error_body)
                error_message = error_json.get(
                    "error",
                    {},
                ).get(
                    "message",
                    error_message,
                )
            except Exception:
                pass

            raise LLMServiceError(
                error_message
            ) from exc

        except (TimeoutError, socket.timeout) as exc:
            raise LLMServiceTimeout(
                "OpenAI request timed out"
            ) from exc

        except URLError as exc:
            raise LLMServiceError(
                f"OpenAI network error: {exc.reason}"
            ) from exc

        except OSError as exc:
            raise LLMServiceError(
                f"OpenAI connection error: {exc}"
            ) from exc

        try:
            response_data = json.loads(raw_body)
        except json.JSONDecodeError as exc:
            raise LLMServiceInvalidResponse(
                "OpenAI returned invalid JSON"
            ) from exc

        if response_data.get("error"):
            raise LLMServiceError(
                response_data["error"].get(
                    "message",
                    "OpenAI request failed",
                )
            )

        parsed_text = None

        for output_item in response_data.get("output", []):
            if output_item.get("type") != "message":
                continue

            for content_item in output_item.get("content", []):
                if content_item.get("type") == "output_text":
                    parsed_text = content_item.get("text")
                    break

            if parsed_text is not None:
                break

        if parsed_text is None:
            raise LLMServiceInvalidResponse(
                "OpenAI returned no structured output"
            )

        try:
            structured_data = json.loads(parsed_text)

            return LLMInterpretation.model_validate(
                structured_data
            )

        except (json.JSONDecodeError, ValueError, TypeError) as exc:
            raise LLMServiceInvalidResponse(
                f"Invalid LLM structured output: {exc}"
            ) from exc
