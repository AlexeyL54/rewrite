"""Конфигурация приложения через переменные окружения."""

from pydantic_settings import BaseSettings, SettingsConfigDict
from pydantic import Field


class Settings(BaseSettings):
    """Настройки приложения.

    Attributes:
        database_url (str): URL подключения к БД.
        base_url (str): Базовый URL LLM-сервиса.
        max_text_length (int): Максимальная допустимая длина входного текста.
        max_history_entries (int): Максимальное количество записей в истории.
        allowed_origins (list[str]): Список разрешённых CORS-источников.
    """

    database_url: str
    base_url: str = Field(validation_alias="LLM_SERVICE_URL")
    max_text_length: int = 1000
    max_history_entries: int = 1000
    allowed_origins: list[str] = [
        "http://localhost:5173",
        "http://127.0.0.1:5173",
    ]

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")


settings = Settings()  # type: ignore
