from fastapi import FastAPI
from pydantic import BaseModel

from app.date_parser import parse_deadline
from app.interpretation_validator import validate_interpretation
from app.reminder_planner import plan_reminder_strategy


app = FastAPI(
    title="P-RAM API",
    version="0.1.0",
)


class InterpretRequest(BaseModel):
    input: str


class InterpretResponse(BaseModel):
    title: str
    type: str
    deadline: str | None
    list_items: list[str]
    reminder_strategy: list[int] | None


@app.get("/health")
def health_check():
    return {"status": "ok"}


@app.post("/v1/interpret", response_model=InterpretResponse)
def interpret(request: InterpretRequest):
    text = request.input.strip()
    normalized = text.lower()

    deadline = parse_deadline(text)

    if (
        "hatırlat" in normalized
        or "sınav" in normalized
        or "randevu" in normalized
        or deadline is not None
    ):
        reminder_strategy = plan_reminder_strategy(
            text=text,
            deadline=deadline,
        )

        validate_interpretation(
            title=text,
            item_type="reminder",
            deadline=deadline,
            list_items=[],
            reminder_strategy=reminder_strategy,
        )

        return {
            "title": text,
            "type": "reminder",
            "deadline": deadline,
            "list_items": [],
            "reminder_strategy": reminder_strategy,
        }

    if "," in text:
        items = [
            item.strip()
            for item in text.split(",")
            if item.strip()
        ]

        validate_interpretation(
            title="Alınacaklar",
            item_type="list",
            deadline=None,
            list_items=items,
            reminder_strategy=None,
        )

        return {
            "title": "Alınacaklar",
            "type": "list",
            "deadline": None,
            "list_items": items,
            "reminder_strategy": None,
        }

    validate_interpretation(
        title=text,
        item_type="task",
        deadline=None,
        list_items=[],
        reminder_strategy=None,
    )

    return {
        "title": text,
        "type": "task",
        "deadline": None,
        "list_items": [],
        "reminder_strategy": None,
    }
