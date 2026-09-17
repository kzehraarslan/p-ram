from __future__ import annotations

import re
from datetime import date, datetime, timezone


TURKISH_MONTHS = {
    "ocak": 1,
    "şubat": 2,
    "mart": 3,
    "nisan": 4,
    "mayıs": 5,
    "haziran": 6,
    "temmuz": 7,
    "ağustos": 8,
    "eylül": 9,
    "ekim": 10,
    "kasım": 11,
    "aralık": 12,
}


def to_utc_iso(target: date) -> str:
    return (
        datetime.combine(
            target,
            datetime.min.time(),
            tzinfo=timezone.utc,
        )
        .isoformat()
        .replace("+00:00", "Z")
    )


def parse_deadline(
    text: str,
    today: date | None = None,
) -> str | None:
    today = today or date.today()
    normalized = text.lower().strip()

    if "bugün" in normalized:
        return to_utc_iso(today)

    if "yarın" in normalized:
        target = date.fromordinal(
            today.toordinal() + 1
        )
        return to_utc_iso(target)

    match = re.search(
        r"\b(\d{1,2})\s+"
        r"(ocak|şubat|mart|nisan|mayıs|haziran|"
        r"temmuz|ağustos|eylül|ekim|kasım|aralık)"
        r"(?:\s+(\d{4}))?\b",
        normalized,
    )

    if not match:
        return None

    day = int(match.group(1))
    month = TURKISH_MONTHS[match.group(2)]

    if match.group(3):
        year = int(match.group(3))
    else:
        year = today.year

    try:
        candidate = date(year, month, day)
    except ValueError:
        return None

    if match.group(3) is None and candidate < today:
        candidate = date(year + 1, month, day)

    return to_utc_iso(candidate)
