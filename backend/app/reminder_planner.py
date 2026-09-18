from __future__ import annotations

import re
from datetime import date, datetime


def _deadline_date(deadline: str) -> date:
    return datetime.fromisoformat(
        deadline.replace("Z", "+00:00")
    ).date()


def _future_offsets(offsets: list[int], days_until: int) -> list[int]:
    return sorted(
        {offset for offset in offsets if 0 <= offset <= days_until},
        reverse=True,
    )


def plan_reminder_strategy(
    text: str,
    deadline: str | None,
    today: date | None = None,
) -> list[int] | None:
    if deadline is None:
        return None

    today = today or date.today()
    target = _deadline_date(deadline)
    days_until = (target - today).days

    if days_until < 0:
        return []

    normalized = text.lower()

    if (
        re.search(r"son hafta.*her gün", normalized)
        or re.search(r"her gün.*son hafta", normalized)
    ):
        return list(range(min(7, days_until), -1, -1))

    if (
        "yaklaştıkça daha sık" in normalized
        or "yaklaştıkça sık" in normalized
    ):
        return _future_offsets([7, 3, 1, 0], days_until)

    if "arada bir" in normalized:
        return _future_offsets([30, 14, 7, 3, 1], days_until)

    return _future_offsets([7, 3, 1], days_until)
