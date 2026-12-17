import httpx
from fastapi import APIRouter

from shared.schemas import TextGenerate
from prompts import SYSTEM_PROMPT
from schemas import OllamaGenerateRequest, OllamaGenerateResponse
from errors import (
    TimeLimitReached,
    ModelConnectionFailed,
    ModelRequestFailed,
    ModelResponseInvalid,
)

router = APIRouter()


@router.get("/health")
async def health():
    """Проверка работоспособности LLM-сервиса.

    Returns:
        dict: {"status": "ok"} при успешном ответе.
    """
    return {"status": "ok"}


@router.post("/generate")
async def generate(payload: TextGenerate) -> str:
    """Переработать текст в заданном стиле через модель.

    Args:
        payload (TextGenerate): Исходные данные для обработки.

    Returns:
        str: Переработанный текст, сгенерированный моделью.
    """
    prompt = (
        f"{SYSTEM_PROMPT}\n\n"
        f"Style: {payload.style_description}\n\n"
        f"Text: {payload.raw_text}"
    )

    ollama_request = OllamaGenerateRequest(
        model=payload.model_name,
        prompt=prompt,
        stream=False,
    )

    try:
        async with httpx.AsyncClient(
            base_url=str(payload.base_url),
            timeout=httpx.Timeout(payload.timeout, connect=5.0),
        ) as client:
            response = await client.post(
                "/api/generate",
                json=ollama_request.model_dump(),
            )
    except httpx.ConnectTimeout:
        raise ModelConnectionFailed
    except httpx.ReadTimeout:
        raise TimeLimitReached
    except httpx.ConnectError:
        raise ModelConnectionFailed

    if response.status_code >= 400:
        try:
            err = response.json().get("error", "unknown error")
        except Exception:
            err = "unknown error"
        raise ModelRequestFailed(f"Ollama error: {err}")

    try:
        answer = OllamaGenerateResponse.model_validate(response.json())
    except Exception:
        raise ModelResponseInvalid

    if not answer.response.strip():
        raise ModelResponseInvalid

    return answer.response
