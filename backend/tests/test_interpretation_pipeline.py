import unittest

from app.interpretation_pipeline import build_interpretation_response
from app.llm_schema import LLMInterpretation


class InterpretationPipelineTests(unittest.TestCase):

    def test_distant_reminder(self):
        llm_result = LLMInterpretation(
            title="Proje teslimi",
            type="reminder",
            deadline_text="3 ay sonra",
            list_items=[],
            reminder_mode="occasional",
        )

        result = build_interpretation_response(
            text="3 ay sonra proje teslimim var, arada bir hatırlat",
            llm_result=llm_result,
        )

        self.assertEqual(result["type"], "reminder")
        self.assertEqual(
            result["deadline"],
            "2026-12-19T00:00:00Z",
        )
        self.assertEqual(
            result["reminder_strategy"],
            [30, 14, 7, 3, 1],
        )

    def test_daily_last_week_reminder(self):
        llm_result = LLMInterpretation(
            title="Sınav",
            type="reminder",
            deadline_text="20 Aralık 2026",
            list_items=[],
            reminder_mode="daily_last_week",
        )

        result = build_interpretation_response(
            text="20 Aralık 2026 tarihinde sınavım var, son hafta her gün hatırlat",
            llm_result=llm_result,
        )

        self.assertEqual(result["type"], "reminder")
        self.assertEqual(
            result["reminder_strategy"],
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

    def test_task_without_deadline_stays_task(self):
        llm_result = LLMInterpretation(
            title="Süt al",
            type="task",
            deadline_text=None,
            list_items=[],
            reminder_mode=None,
        )

        result = build_interpretation_response(
            text="Süt al",
            llm_result=llm_result,
        )

        self.assertEqual(result["type"], "task")
        self.assertIsNone(result["deadline"])
        self.assertIsNone(result["reminder_strategy"])

    def test_task_with_deadline_stays_task(self):
        llm_result = LLMInterpretation(
            title="Kütüphaneden kitap al",
            type="task",
            deadline_text="yarın",
            list_items=[],
            reminder_mode=None,
        )

        result = build_interpretation_response(
            text="Yarın kütüphaneden kitap al",
            llm_result=llm_result,
        )

        self.assertEqual(result["type"], "task")
        self.assertIsNotNone(result["deadline"])
        self.assertIsNone(result["reminder_strategy"])

    def test_deadline_without_reminder_intent_corrects_llm_reminder(self):
        llm_result = LLMInterpretation(
            title="Kütüphaneden kitap al",
            type="reminder",
            deadline_text="yarın",
            list_items=[],
            reminder_mode="default",
        )

        result = build_interpretation_response(
            text="Yarın kütüphaneden kitap al",
            llm_result=llm_result,
        )

        self.assertEqual(result["type"], "task")
        self.assertIsNotNone(result["deadline"])
        self.assertIsNone(result["reminder_strategy"])

    def test_explicit_reminder_intent_stays_reminder(self):
        llm_result = LLMInterpretation(
            title="Kütüphaneden kitap al",
            type="reminder",
            deadline_text="yarın",
            list_items=[],
            reminder_mode="default",
        )

        result = build_interpretation_response(
            text="Yarın kütüphaneden kitap al, hatırlat",
            llm_result=llm_result,
        )

        self.assertEqual(result["type"], "reminder")
        self.assertIsNotNone(result["deadline"])
        self.assertEqual(
            result["reminder_strategy"],
            [1],
        )

    def test_list_stays_list(self):
        llm_result = LLMInterpretation(
            title="Alışveriş listesi",
            type="list",
            deadline_text=None,
            list_items=[
                "Süt",
                "Yumurta",
                "Kahve",
            ],
            reminder_mode=None,
        )

        result = build_interpretation_response(
            text="Süt, yumurta, kahve",
            llm_result=llm_result,
        )

        self.assertEqual(result["type"], "list")
        self.assertEqual(
            result["list_items"],
            [
                "Süt",
                "Yumurta",
                "Kahve",
            ],
        )
        self.assertIsNone(result["deadline"])
        self.assertIsNone(result["reminder_strategy"])


if __name__ == "__main__":
    unittest.main()
