"""Pydantic схемы сервиса core."""

from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field
from shared.types import HttpUrl, NonEmptyStr, PositiveInt, TimeOut


class TextProcess(BaseModel):
    """Схема исходных данных для генерации текста.

    Attributes:
        raw_text (NonEmptyStr): Исходный текст.
        style (NonEmptyStr): Название стиля генерируемого текста.
        model_connection_id (int): Уникальный идентификатор модели в БД.
    """

    raw_text: NonEmptyStr
    style: NonEmptyStr
    model_connection_id: int = Field(gt=0)


class HistoryEntryCreate(BaseModel):
    """Схема создания записи в истории.

    Attributes:
        raw_text (NonEmptyStr): Исходный текст.
        processed_text (NonEmptyStr | None): Сгенерированный текст.
        style (NonEmptyStr): Название стиля сгенерированного текста.
        draft (bool): Флаг, описывающий, является ли запись черновиком.
    """

    raw_text: NonEmptyStr
    processed_text: NonEmptyStr | None = None
    style: NonEmptyStr
    draft: bool


class HistoryEntryGet(BaseModel):
    """Схема записи в истории.

    Attributes:
        id (int): Идентификатор записи.
        raw_text (str): Исходный текст.
        processed_text (str | None): Сгенерированный текст.
        style (str): Название стиля.
        draft (bool): Флаг черновика.
        date (datetime): Дата создания записи.
    """

    model_config = ConfigDict(from_attributes=True)

    id: int
    raw_text: str
    processed_text: str | None = None
    style: str
    draft: bool
    date: datetime


class DraftUpdate(BaseModel):
    """Схема обновления черновика записи истории.

    Attributes:
        id (PositiveInt): Идентификатор записи.
        processed_text (NonEmptyStr | None): Сгенерированный текст.
        raw_text (NonEmptyStr | None): Исходный текст.
        style (NonEmptyStr | None): Название стиля.
    """

    id: PositiveInt
    processed_text: NonEmptyStr | None = None
    raw_text: NonEmptyStr | None = None
    style: NonEmptyStr | None = None


class ModelConnectionCreate(BaseModel):
    """Схема создания подключения к модели.

    Attributes:
        model_name (NonEmptyStr): Название модели.
        base_url (HttpUrl): Базовый URL модели.
        timeout (TimeOut): Таймаут запроса.
    """

    model_name: NonEmptyStr
    base_url: HttpUrl
    timeout: TimeOut


class ModelConnectionUpdate(BaseModel):
    """Схема обновления подключения к модели.

    Attributes:
        id (int): Идентификатор подключения.
        model_name (NonEmptyStr | None): Название модели.
        base_url (HttpUrl | None): Базовый URL модели.
        timeout (TimeOut | None): Таймаут запроса.
    """

    id: int = Field(gt=0)
    model_name: NonEmptyStr | None = None
    base_url: HttpUrl | None = None
    timeout: TimeOut | None = None


class ModelConnectionGet(BaseModel):
    """Схема подключения к модели.

    Attributes:
        id (int): Идентификатор подключения.
        model_name (str): Название модели.
        base_url (HttpUrl): Базовый URL модели.
        timeout (int): Таймаут запроса.
    """

    model_config = ConfigDict(from_attributes=True)

    id: int
    model_name: str
    base_url: HttpUrl
    timeout: int


class StyleEntryGet(BaseModel):
    """Схема стиля.

    Attributes:
        style (str): Название стиля.
        description (str): Описание стиля.
    """

    model_config = ConfigDict(from_attributes=True)

    style: str
    description: str
