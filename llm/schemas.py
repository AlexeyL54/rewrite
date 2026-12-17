"""Pydantic схемы сервиса llm."""

from pydantic import BaseModel, ConfigDict
from shared.types import NonEmptyStr


class OllamaGenerateRequest(BaseModel):
    """Схема запроса для генерации текста.

    Attributes:
        model (NonEmptyStr): Название модели.
        prompt (NonEmptyStr): Промпт.
        stream (bool): Флаг стриминга.
        options (dict | None): Дополнительные необязательные параметры работы модели.
    """

    model: NonEmptyStr
    prompt: NonEmptyStr
    stream: bool = False
    options: dict | None = None


class OllamaGenerateResponse(BaseModel):
    """Схема ответа модели.

    Attributes:
        model (str): Название модели.
        created_at (str): Время генерации в формате ISO 8601.
        response (NonEmptyStr): Сгенерированный текст.
        done (bool): Флаг завершения генерации.
        done_reason (str | None): Причина остановки генерации.
        total_duration (int | None): Общее время генерации в наносекундах.
        load_duration (int | None): Время загрузки модели в наносекундах.
        prompt_eval_count (int | None): Количество токенов во входном промпте.
        prompt_eval_duration (int | None): Время оценки промпта в наносекундах.
        eval_count (int | None): Количество сгенерированных токенов.
        eval_duration (int | None): Время генерации токенов в наносекундах.
    """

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
