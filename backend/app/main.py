from fastapi import FastAPI
from pydantic import BaseModel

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


@app.get("/health")
def health_check():
    return {"status": "ok"}


@app.post("/v1/interpret", response_model=InterpretResponse)
def interpret(request: InterpretRequest):
    text = request.input.strip()
    normalized = text.lower()

    if (
        "hatırlat" in normalized
        or "sınav" in normalized
        or "randevu" in normalized
    ):
        return {
            "title": text,
            "type": "reminder",
            "deadline": None,
            "list_items": [],
        }

    if "," in text:
        items = [
            item.strip()
            for item in text.split(",")
            if item.strip()
        ]

        return {
            "title": "Alınacaklar",
            "type": "list",
            "deadline": None,
            "list_items": items,
        }

    return {
        "title": text,
        "type": "task",
        "deadline": None,
        "list_items": [],
    }
