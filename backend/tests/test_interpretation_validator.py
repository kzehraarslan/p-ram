import unittest

from app.interpretation_validator import validate_interpretation


class InterpretationValidatorTests(unittest.TestCase):

    def test_valid_task(self):
        validate_interpretation(
            title="Süt al",
            item_type="task",
            deadline=None,
            list_items=[],
            reminder_strategy=None,
        )

    def test_valid_list(self):
        validate_interpretation(
            title="Alınacaklar",
            item_type="list",
            deadline=None,
            list_items=["Süt", "Yumurta"],
            reminder_strategy=None,
        )

    def test_valid_reminder(self):
        validate_interpretation(
            title="Sınav",
            item_type="reminder",
            deadline="2026-12-20T00:00:00Z",
            list_items=[],
            reminder_strategy=[7, 3, 1],
        )

    def test_empty_title_is_invalid(self):
        with self.assertRaises(ValueError):
            validate_interpretation(
                title="   ",
                item_type="task",
                deadline=None,
                list_items=[],
                reminder_strategy=None,
            )

    def test_list_without_items_is_invalid(self):
        with self.assertRaises(ValueError):
            validate_interpretation(
                title="Alınacaklar",
                item_type="list",
                deadline=None,
                list_items=[],
                reminder_strategy=None,
            )

    def test_task_cannot_have_deadline(self):
        with self.assertRaises(ValueError):
            validate_interpretation(
                title="Süt al",
                item_type="task",
                deadline="2026-12-20T00:00:00Z",
                list_items=[],
                reminder_strategy=None,
            )

    def test_negative_reminder_offset_is_invalid(self):
        with self.assertRaises(ValueError):
            validate_interpretation(
                title="Sınav",
                item_type="reminder",
                deadline="2026-12-20T00:00:00Z",
                list_items=[],
                reminder_strategy=[7, -1],
            )

    def test_unsorted_reminder_strategy_is_invalid(self):
        with self.assertRaises(ValueError):
            validate_interpretation(
                title="Sınav",
                item_type="reminder",
                deadline="2026-12-20T00:00:00Z",
                list_items=[],
                reminder_strategy=[1, 7, 3],
            )


if __name__ == "__main__":
    unittest.main()
