from __future__ import annotations


def validate_interpretation(
    *,
    title: str,
    item_type: str,
    deadline: str | None,
    list_items: list[str],
    reminder_strategy: list[int] | None,
) -> None:
    if not title.strip():
        raise ValueError("title cannot be empty")

    if item_type not in {"task", "list", "reminder"}:
        raise ValueError(f"unsupported type: {item_type}")

    if item_type == "list":
        if not list_items:
            raise ValueError("list must contain at least one item")

        if deadline is not None:
            raise ValueError("list cannot have a deadline")

        if reminder_strategy is not None:
            raise ValueError("list cannot have a reminder strategy")

    if item_type == "task":
        if reminder_strategy is not None:
            raise ValueError("task cannot have a reminder strategy")

    if item_type == "reminder":
        if deadline is None:
            raise ValueError("reminder must have a deadline")

    if reminder_strategy is not None:
        if deadline is None:
            raise ValueError(
                "reminder strategy requires a deadline"
            )

        if any(offset < 0 for offset in reminder_strategy):
            raise ValueError(
                "reminder offsets cannot be negative"
            )

        if reminder_strategy != sorted(
            set(reminder_strategy),
            reverse=True,
        ):
            raise ValueError(
                "reminder offsets must be unique and descending"
            )
