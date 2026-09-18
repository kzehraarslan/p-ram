import unittest

from datetime import date

from app.date_parser import parse_deadline


class DateParserTests(unittest.TestCase):

    def test_days_after(self):
        result = parse_deadline(
            "15 gün sonra teslim",
            today=date(2026, 9, 19),
        )

        self.assertEqual(
            result,
            "2026-10-04T00:00:00Z",
        )

    def test_weeks_after(self):
        result = parse_deadline(
            "2 hafta sonra sınav",
            today=date(2026, 9, 19),
        )

        self.assertEqual(
            result,
            "2026-10-03T00:00:00Z",
        )

    def test_next_week(self):
        result = parse_deadline(
            "gelecek hafta proje teslimi",
            today=date(2026, 9, 19),
        )

        self.assertEqual(
            result,
            "2026-09-26T00:00:00Z",
        )

    def test_next_month(self):
        result = parse_deadline(
            "gelecek ay proje teslimi",
            today=date(2026, 9, 19),
        )

        self.assertEqual(
            result,
            "2026-10-19T00:00:00Z",
        )

    def test_upcoming_monday(self):
        result = parse_deadline(
            "önümüzdeki pazartesi toplantı",
            today=date(2026, 9, 19),
        )

        self.assertEqual(
            result,
            "2026-09-21T00:00:00Z",
        )

    def test_friday(self):
        result = parse_deadline(
            "cuma günü sınav",
            today=date(2026, 9, 19),
        )

        self.assertEqual(
            result,
            "2026-09-25T00:00:00Z",
        )

    def test_end_of_month(self):
        result = parse_deadline(
            "ayın son günü proje teslimi",
            today=date(2026, 9, 19),
        )

        self.assertEqual(
            result,
            "2026-09-30T00:00:00Z",
        )

    def test_today(self):
        result = parse_deadline(
            "bugün teslim",
            today=date(2026, 9, 19),
        )

        self.assertEqual(
            result,
            "2026-09-19T00:00:00Z",
        )

    def test_tomorrow(self):
        result = parse_deadline(
            "yarın teslim",
            today=date(2026, 9, 19),
        )

        self.assertEqual(
            result,
            "2026-09-20T00:00:00Z",
        )

    def test_invalid_calendar_date(self):
        result = parse_deadline(
            "32 eylül teslim",
            today=date(2026, 9, 19),
        )

        self.assertIsNone(result)

    def test_past_date_without_year_moves_to_next_year(self):
        result = parse_deadline(
            "10 mart teslim",
            today=date(2026, 9, 19),
        )

        self.assertEqual(
            result,
            "2027-03-10T00:00:00Z",
        )

    def test_explicit_year_does_not_roll_forward(self):
        result = parse_deadline(
            "10 mart 2025 teslim",
            today=date(2026, 9, 19),
        )

        self.assertEqual(
            result,
            "2025-03-10T00:00:00Z",
        )


if __name__ == "__main__":
    unittest.main()
