from pydantic import BaseModel, ConfigDict
from shared.types import NonEmptyStr


class OllamaGenerateRequest(BaseModel):
    model: NonEmptyStr
    prompt: NonEmptyStr
    stream: bool = False
    options: dict | None = None


class OllamaGenerateResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    model: str
    created_at: str
    response: NonEmptyStr
    done: bool
    done_reason: str | None = None
    total_duration: int | None = None
    load_duration: int | None = None
    prompt_eval_count: int | None = None
    prompt_eval_duration: int | None = None
    eval_count: int | None = None
    eval_duration: int | None = None
