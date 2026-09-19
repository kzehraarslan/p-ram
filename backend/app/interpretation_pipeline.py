from __future__ import annotations

from app.date_parser import parse_deadline
from app.interpretation_validator import validate_interpretation
from app.llm_schema import LLMInterpretation
from app.reminder_planner import plan_reminder_strategy


def build_interpretation_response(
    text: str,
    llm_result: LLMInterpretation,
) -> dict:
    deadline = None

    if llm_result.deadline_text is not None:
        deadline = parse_deadline(
            llm_result.deadline_text,
        )

    item_type = llm_result.type

    if (
        item_type == "task"
        and (
            deadline is not None
            or llm_result.reminder_mode is not None
        )
    ):
        item_type = "reminder"

    list_items = llm_result.list_items

    if item_type == "list":
        reminder_strategy = None
    elif item_type == "reminder":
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
