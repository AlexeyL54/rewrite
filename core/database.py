"""Модели SQLAlchemy для истории преобразований, стилей и подключений моделей."""

from datetime import datetime

from sqlalchemy import DateTime, ForeignKey
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column


class Base(DeclarativeBase):
    """Базовый класс для всех моделей SQLAlchemy."""


class History(Base):
    """Запись истории преобразований текста.

    Attributes:
        id: Уникальный идентификатор записи.
        raw_text: Исходный текст.
        processed_text: Переработанный текст (может быть пустым для черновиков).
        style: Название стиля преобразования.
        date: Дата и время создания записи.
        draft: Флаг черновика.
    """
    __tablename__ = "history"

    id: Mapped[int] = mapped_column(primary_key=True)
    raw_text: Mapped[str]
    processed_text: Mapped[str | None]
    style: Mapped[str] = mapped_column(ForeignKey("styles.style"))
    date: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    draft: Mapped[bool]


class Styles(Base):
    """Доступный стиль преобразования текста.

    Attributes:
        style: Название стиля.
        description: Описание стиля.
    """
    __tablename__ = "styles"

    style: Mapped[str] = mapped_column(primary_key=True)
    description: Mapped[str | None]


class Models(Base):
    """Подключение к LLM-модели.

    Attributes:
        id: Уникальный идентификатор подключения.
        model_name: Название модели.
        base_url: URL LLM-сервиса.
        timeout: Таймаут в секундах.
    """
    __tablename__ = "models"

    id: Mapped[int] = mapped_column(primary_key=True)
    model_name: Mapped[str]
    base_url: Mapped[str]
    timeout: Mapped[int]
