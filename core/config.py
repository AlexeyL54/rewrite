from pydantic_settings import BaseSettings, SettingsConfigDict
from pydantic import Field


class Settings(BaseSettings):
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
