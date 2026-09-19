from __future__ import annotations

import json
import os
from urllib import request

from dotenv import load_dotenv

from app.llm_schema import LLMInterpretation


load_dotenv()


class LLMInterpreter:
    def __init__(self) -> None:
        self.api_key = os.getenv("OPENAI_API_KEY")
        self.model = os.getenv("OPENAI_MODEL")

        if not self.api_key:
            raise RuntimeError("OPENAI_API_KEY is not configured")

        if not self.model:
            raise RuntimeError("OPENAI_MODEL is not configured")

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
                        "- If the user asks to be reminded, mentions a reminder "
                        "frequency, or asks for repeated reminders, type MUST be "
                        "reminder.\n"
                        "- If deadline_text is not null, type MUST be reminder "
                        "because P-RAM currently models deadline-bearing items "
                        "as reminders.\n"
                        "- Extract the intended title.\n"
                        "- Extract list items only for list requests.\n"
                        "- Extract the user's natural-language deadline phrase "
                        "into deadline_text.\n"
                        "- Do not calculate or convert dates.\n"
                        "- Preserve the user's temporal expression in "
                        "deadline_text.\n"
                        "- Choose reminder_mode only when reminder intent is "
                        "expressed.\n"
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

        body = json.dumps(payload).encode("utf-8")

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
            with request.urlopen(http_request, timeout=30) as response:
                response_data = json.loads(
                    response.read().decode("utf-8")
                )
        except Exception as exc:
            raise RuntimeError(
                f"OpenAI request failed: {exc}"
            ) from exc

        if response_data.get("error"):
            raise RuntimeError(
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
            raise RuntimeError(
                "OpenAI returned no structured output"
            )

        try:
            structured_data = json.loads(parsed_text)
            return LLMInterpretation.model_validate(structured_data)
        except Exception as exc:
            raise RuntimeError(
                f"Invalid LLM structured output: {exc}"
            ) from exc
