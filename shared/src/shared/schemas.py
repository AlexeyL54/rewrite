"""Общие Pydantic схемы для обоих сервисов."""

from pydantic import BaseModel
from shared.types import NonEmptyStr, HttpUrl, TimeOut


class TextGenerate(BaseModel):
    """Схема запроса на генерацию текста.

    Attributes:
        raw_text: Исходный текст.
        style: Название стиля.
        style_description: Описание стиля.
        base_url: Базовый URL модели.
        model_name: Название модели.
        timeout: Таймаут запроса.
    """

    raw_text: NonEmptyStr
    style: NonEmptyStr
    style_description: NonEmptyStr
    base_url: HttpUrl
    model_name: NonEmptyStr
    timeout: TimeOut
