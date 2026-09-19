from __future__ import annotations

import re

from app.date_parser import parse_deadline
from app.interpretation_validator import validate_interpretation
from app.llm_schema import LLMInterpretation
from app.reminder_planner import plan_reminder_strategy


def _has_explicit_reminder_intent(
    text: str,
    reminder_mode: str | None,
) -> bool:
    if reminder_mode in {
        "progressive",
        "occasional",
        "daily_last_week",
    }:
        return True

    normalized = text.lower()

    reminder_patterns = [
        r"\bhatırlat\w*\b",
        r"\bhaber ver\b",
        r"\buyar\w*\b",
        r"\bunutturma\w*\b",
    ]

    return any(
        re.search(pattern, normalized)
        for pattern in reminder_patterns
    )


def build_interpretation_response(
    text: str,
    llm_result: LLMInterpretation,
) -> dict:
    deadline = None

    if llm_result.deadline_text is not None:
        deadline = parse_deadline(
            llm_result.deadline_text,
        )

    explicit_reminder_intent = _has_explicit_reminder_intent(
        text=text,
        reminder_mode=llm_result.reminder_mode,
    )

    if (
        llm_result.type == "reminder"
        and explicit_reminder_intent
    ):
        item_type = "reminder"
    elif llm_result.type == "list":
        item_type = "list"
    else:
        item_type = "task"

    list_items = llm_result.list_items

    if item_type == "reminder":
        reminder_strategy = plan_reminder_strategy(
            text=text,
            deadline=deadline,
        )
    else:
        reminder_strategy = None

    validate_interpretation(
        title=llm_result.title,
        item_type=item_type,
        deadline=deadline,
        list_items=list_items,
        reminder_strategy=reminder_strategy,
    )

    return {
        "title": llm_result.title,
        "type": item_type,
        "deadline": deadline,
        "list_items": list_items,
        "reminder_strategy": reminder_strategy,
    }
