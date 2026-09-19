import json
import unittest
from unittest.mock import patch

from app.llm_interpreter import LLMInterpreter


class FakeHTTPResponse:
    def __init__(self, payload: dict):
        self.payload = payload

    def __enter__(self):
        return self

    def __exit__(self, exc_type, exc_value, traceback):
        return False

    def read(self):
        return json.dumps(self.payload).encode("utf-8")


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
        self.assertEqual(result.reminder_mode, "daily_last_week")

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
    def test_invalid_api_response_raises(self, mock_urlopen):
        mock_urlopen.return_value = FakeHTTPResponse(
            {
                "error": {
                    "message": "test error",
                }
            }
        )

        with self.assertRaises(RuntimeError):
            LLMInterpreter().interpret("Süt al")


if __name__ == "__main__":
    unittest.main()
