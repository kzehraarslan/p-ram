from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

from app.interpretation_pipeline import build_interpretation_response
from app.interpretation_validator import validate_interpretation
from app.llm_interpreter import (
    LLMInterpreter,
    LLMServiceError,
    LLMServiceTimeout,
)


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


llm_interpreter = LLMInterpreter()


@app.get("/health")
def health_check():
    return {"status": "ok"}


@app.post(
    "/v1/interpret",
    response_model=InterpretResponse,
)
def interpret(request: InterpretRequest):
    text = request.input.strip()

    if not text:
        raise HTTPException(
            status_code=422,
            detail="Input cannot be empty.",
        )

    try:
        llm_result = llm_interpreter.interpret(text)

        result = build_interpretation_response(
            text=text,
            llm_result=llm_result,
        )

        validate_interpretation(
            title=result["title"],
            item_type=result["type"],
            deadline=result["deadline"],
            list_items=result["list_items"],
            reminder_strategy=result["reminder_strategy"],
        )

        return result

    except LLMServiceTimeout as exc:
        raise HTTPException(
            status_code=504,
            detail="AI service timed out. Please try again.",
        ) from exc

    except LLMServiceError as exc:
        raise HTTPException(
            status_code=503,
            detail="AI service is temporarily unavailable.",
        ) from exc
