import unittest
from unittest.mock import patch

from app.llm_schema import LLMInterpretation
from app.main import InterpretRequest, interpret


class BehaviorContractTests(unittest.TestCase):

    def _interpret(
        self,
        text: str,
        llm_result: LLMInterpretation,
    ):
        with patch(
            "app.main.llm_interpreter.interpret",
            return_value=llm_result,
        ):
            return interpret(
                InterpretRequest(input=text)
            )

    def test_plain_task(self):
        response = self._interpret(
            "Süt al",
            LLMInterpretation(
                title="Süt al",
                type="task",
                deadline_text=None,
                list_items=[],
                reminder_mode=None,
            ),
        )

        self.assertEqual(response["type"], "task")
        self.assertEqual(response["list_items"], [])
        self.assertIsNone(response["deadline"])
        self.assertIsNone(response["reminder_strategy"])

    def test_list(self):
        response = self._interpret(
            "Süt, yumurta, kahve",
            LLMInterpretation(
                title="Alışveriş listesi",
                type="list",
                deadline_text=None,
                list_items=[
                    "Süt",
                    "yumurta",
                    "kahve",
                ],
                reminder_mode=None,
            ),
        )

        self.assertEqual(response["type"], "list")
        self.assertEqual(
            response["list_items"],
            [
                "Süt",
                "yumurta",
                "kahve",
            ],
        )
        self.assertIsNone(response["deadline"])
        self.assertIsNone(response["reminder_strategy"])

    def test_reminder_with_explicit_deadline(self):
        response = self._interpret(
            "20 Aralık 2026'da diferansiyel sınavım var, yaklaştıkça daha sık hatırlat",
            LLMInterpretation(
                title="Diferansiyel sınavı",
                type="reminder",
                deadline_text="20 Aralık 2026",
                list_items=[],
                reminder_mode="progressive",
            ),
        )

        self.assertEqual(response["type"], "reminder")
        self.assertIsNotNone(response["deadline"])
        self.assertEqual(
            response["reminder_strategy"],
            [7, 3, 1, 0],
        )

    def test_tomorrow_reminder(self):
        response = self._interpret(
            "Yarın diferansiyel sınavım var, hatırlat",
            LLMInterpretation(
                title="Diferansiyel sınavı",
                type="reminder",
                deadline_text="Yarın",
                list_items=[],
                reminder_mode="default",
            ),
        )

        self.assertEqual(response["type"], "reminder")
        self.assertIsNotNone(response["deadline"])

    def test_distant_project_reminder(self):
        response = self._interpret(
            "3 ay sonra proje teslimim var, arada bir hatırlat",
            LLMInterpretation(
                title="Proje teslimi",
                type="reminder",
                deadline_text="3 ay sonra",
                list_items=[],
                reminder_mode="occasional",
            ),
        )

        self.assertEqual(response["type"], "reminder")
        self.assertIsNotNone(response["deadline"])
        self.assertEqual(
            response["reminder_strategy"],
            [30, 14, 7, 3, 1],
        )

    def test_daily_last_week_through_interpreter(self):
        response = self._interpret(
            "20 Aralık 2026'da sınavım var, son hafta her gün hatırlat",
            LLMInterpretation(
                title="Sınav",
                type="reminder",
                deadline_text="20 Aralık 2026",
                list_items=[],
                reminder_mode="daily_last_week",
            ),
        )

        self.assertEqual(response["type"], "reminder")
        self.assertIsNotNone(response["deadline"])
        self.assertEqual(
            response["reminder_strategy"],
            [
                7,
                6,
                5,
                4,
                3,
                2,
                1,
                0,
            ],
        )


if __name__ == "__main__":
    unittest.main()
