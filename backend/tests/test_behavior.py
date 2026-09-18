import unittest

from app.main import InterpretRequest, interpret


class BehaviorContractTests(unittest.TestCase):

    def test_plain_task(self):
        response = interpret(
            InterpretRequest(input="Süt al")
        )

        self.assertEqual(response["type"], "task")
        self.assertEqual(response["list_items"], [])
        self.assertIsNone(response["deadline"])

    def test_list(self):
        response = interpret(
            InterpretRequest(input="Süt, yumurta, kahve")
        )

        self.assertEqual(response["type"], "list")
        self.assertEqual(
            response["list_items"],
            ["Süt", "yumurta", "kahve"],
        )

    def test_reminder_with_explicit_deadline(self):
        response = interpret(
            InterpretRequest(
                input="20 Aralık 2026'da diferansiyel sınavım var, yaklaştıkça daha sık hatırlat"
            )
        )

        self.assertEqual(response["type"], "reminder")
        self.assertIsNotNone(response["deadline"])
        self.assertEqual(
            response["reminder_strategy"],
            [7, 3, 1, 0],
        )

    def test_tomorrow_reminder(self):
        response = interpret(
            InterpretRequest(
                input="Yarın diferansiyel sınavım var, hatırlat"
            )
        )

        self.assertEqual(response["type"], "reminder")
        self.assertIsNotNone(response["deadline"])

    def test_distant_project_reminder(self):
        response = interpret(
            InterpretRequest(
                input="3 ay sonra proje teslimim var, arada bir hatırlat"
            )
        )

        self.assertEqual(response["type"], "reminder")
        self.assertIsNotNone(response["deadline"])
        self.assertEqual(
            response["reminder_strategy"],
            [30, 14, 7, 3, 1],
        )

    def test_daily_last_week_through_interpreter(self):
        response = interpret(
            InterpretRequest(
                input="20 Aralık 2026'da sınavım var, son hafta her gün hatırlat"
            )
        )

        self.assertEqual(response["type"], "reminder")
        self.assertIsNotNone(response["deadline"])
        self.assertEqual(
            response["reminder_strategy"],
            [7, 6, 5, 4, 3, 2, 1, 0],
        )


if __name__ == "__main__":
    unittest.main()
