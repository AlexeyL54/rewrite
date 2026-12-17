"""Общие Pydantic схемы для обоих сервисов."""

from pydantic import BaseModel
from shared.types import NonEmptyStr, HttpUrl, TimeOut


class TextGenerate(BaseModel):
    """Схема запроса на генерацию текста.

    Attributes:
        raw_text (NonEmptyStr): Исходный текст.
        style (NonEmptyStr): Название стиля.
        style_description (NonEmptyStr): Описание стиля.
        base_url (HttpUrl): Базовый URL модели.
        model_name (NonEmptyStr): Название модели.
        timeout (TimeOut): Таймаут запроса.
    """

    raw_text: NonEmptyStr
    style: NonEmptyStr
    style_description: NonEmptyStr
    base_url: HttpUrl
    model_name: NonEmptyStr
    timeout: TimeOut
