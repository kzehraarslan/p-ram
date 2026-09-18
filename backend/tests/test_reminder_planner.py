import unittest
from datetime import date

from app.reminder_planner import plan_reminder_strategy


class ReminderPlannerTests(unittest.TestCase):

    def test_progressive_strategy(self):
        result = plan_reminder_strategy(
            "20 Eylül'de sınavım var, yaklaştıkça daha sık hatırlat",
            "2026-09-20T00:00:00Z",
            today=date(2026, 9, 10),
        )

        self.assertEqual(result, [7, 3, 1, 0])

    def test_distant_strategy(self):
        result = plan_reminder_strategy(
            "3 ay sonra proje teslimim var, arada bir hatırlat",
            "2026-12-19T00:00:00Z",
            today=date(2026, 9, 19),
        )

        self.assertEqual(result, [30, 14, 7, 3, 1])

    def test_daily_last_week(self):
        result = plan_reminder_strategy(
            "son hafta her gün hatırlat",
            "2026-09-20T00:00:00Z",
            today=date(2026, 9, 10),
        )

        self.assertEqual(result, [7, 6, 5, 4, 3, 2, 1, 0])


if __name__ == "__main__":
    unittest.main()
