import io
import json
import socket
import unittest
from unittest.mock import patch
from urllib.error import HTTPError

from app.llm_interpreter import (
    LLMInterpreter,
    LLMServiceError,
    LLMServiceInvalidResponse,
    LLMServiceTimeout,
)


class FakeHTTPResponse:
    def __init__(self, payload: dict):
        self.payload = payload

    def __enter__(self):
        return self

    def __exit__(self, exc_type, exc_value, traceback):
        return False

    def read(self):
        return json.dumps(
            self.payload,
            ensure_ascii=False,
        ).encode("utf-8")


class LLMInterpreterTests(unittest.TestCase):

    def _response_payload(self, structured_data: dict) -> dict:
        return {
            "output": [
                {
                    "type": "message",
                    "content": [
                        {
                            "type": "output_text",
                            "text": json.dumps(
                                structured_data,
                                ensure_ascii=False,
                            ),
                        }
                    ],
                }
            ]
        }

    @patch("app.llm_interpreter.request.urlopen")
    def test_reminder_response(self, mock_urlopen):
        mock_urlopen.return_value = FakeHTTPResponse(
            self._response_payload(
                {
                    "title": "Diferansiyel sınavı",
                    "type": "reminder",
                    "deadline_text": "yarın",
                    "list_items": [],
                    "reminder_mode": "daily_last_week",
                }
            )
        )

        result = LLMInterpreter().interpret(
            "Yarın diferansiyel sınavım var, son hafta her gün hatırlat"
        )

        self.assertEqual(result.title, "Diferansiyel sınavı")
        self.assertEqual(result.type, "reminder")
        self.assertEqual(result.deadline_text, "yarın")
        self.assertEqual(
            result.reminder_mode,
            "daily_last_week",
        )

    @patch("app.llm_interpreter.request.urlopen")
    def test_list_response(self, mock_urlopen):
        mock_urlopen.return_value = FakeHTTPResponse(
            self._response_payload(
                {
                    "title": "Alışveriş listesi",
                    "type": "list",
                    "deadline_text": None,
                    "list_items": [
                        "Süt",
                        "Yumurta",
                        "Kahve",
                    ],
                    "reminder_mode": None,
                }
            )
        )

        result = LLMInterpreter().interpret(
            "Süt, yumurta, kahve"
        )

        self.assertEqual(result.type, "list")
        self.assertEqual(
            result.list_items,
            [
                "Süt",
                "Yumurta",
                "Kahve",
            ],
        )

    @patch("app.llm_interpreter.request.urlopen")
    def test_timeout_raises_timeout_error(self, mock_urlopen):
        mock_urlopen.side_effect = socket.timeout()

        with self.assertRaises(LLMServiceTimeout):
            LLMInterpreter().interpret("Süt al")

    @patch("app.llm_interpreter.request.urlopen")
    def test_http_error_raises_service_error(self, mock_urlopen):
        error_body = io.BytesIO(
            json.dumps(
                {
                    "error": {
                        "message": "test error",
                    }
                }
            ).encode("utf-8")
        )

        mock_urlopen.side_effect = HTTPError(
            url="https://api.openai.com/v1/responses",
            code=500,
            msg="Server Error",
            hdrs={},
            fp=error_body,
        )

        with self.assertRaises(LLMServiceError):
            LLMInterpreter().interpret("Süt al")

    @patch("app.llm_interpreter.request.urlopen")
    def test_invalid_json_raises_invalid_response(self, mock_urlopen):
        class InvalidJSONResponse(FakeHTTPResponse):
            def read(self):
                return b"not valid json"

        mock_urlopen.return_value = InvalidJSONResponse({})

        with self.assertRaises(LLMServiceInvalidResponse):
            LLMInterpreter().interpret("Süt al")

    @patch("app.llm_interpreter.request.urlopen")
    def test_missing_structured_output_raises_invalid_response(
        self,
        mock_urlopen,
    ):
        mock_urlopen.return_value = FakeHTTPResponse(
            {
                "output": [],
            }
        )

        with self.assertRaises(LLMServiceInvalidResponse):
            LLMInterpreter().interpret("Süt al")


if __name__ == "__main__":
    unittest.main()
