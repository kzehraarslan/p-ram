from __future__ import annotations

from typing import Literal

from pydantic import BaseModel, Field


MemoryType = Literal[
    "task",
    "list",
    "reminder",
]

ReminderMode = Literal[
    "default",
    "progressive",
    "occasional",
    "daily_last_week",
]


class LLMInterpretation(BaseModel):
    title: str = Field(
        description="A concise title describing what the user wants to remember."
    )

    type: MemoryType = Field(
        description="The type of memory item."
    )

    deadline_text: str | None = Field(
        default=None,
        description=(
            "The exact natural-language phrase from the user's input "
            "that expresses the deadline. Do not convert it to a date."
        ),
    )

    list_items: list[str] = Field(
        default_factory=list,
        description="Items extracted when the type is list.",
    )

    reminder_mode: ReminderMode | None = Field(
        default=None,
        description=(
            "The reminder intention expressed by the user. "
            "Use default when a reminder is requested without a "
            "specific frequency preference."
        ),
    )
