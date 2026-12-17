"""Модели SQLAlchemy для истории преобразований, стилей и подключений моделей."""

from datetime import datetime

from sqlalchemy import DateTime, ForeignKey
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column


class Base(DeclarativeBase):
    """Базовый класс для всех моделей SQLAlchemy."""


class History(Base):
    """Запись истории преобразований текста.

    Attributes:
        id (int): Уникальный идентификатор записи.
        raw_text (str): Исходный текст.
        processed_text (str | None): Переработанный текст (может быть пустым для черновиков).
        style (str): Название стиля преобразования.
        date (datetime): Дата и время создания записи.
        draft (bool): Флаг черновика.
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
        style (str): Название стиля.
        description (str | None): Описание стиля.
    """

    __tablename__ = "styles"

    style: Mapped[str] = mapped_column(primary_key=True)
    description: Mapped[str | None]


class Models(Base):
    """Подключение к LLM-модели.

    Attributes:
        id (int): Уникальный идентификатор подключения.
        model_name (str): Название модели.
        base_url (str): URL LLM-сервиса.
        timeout (int): Таймаут в секундах.
    """

    __tablename__ = "models"

    id: Mapped[int] = mapped_column(primary_key=True)
    model_name: Mapped[str]
    base_url: Mapped[str]
    timeout: Mapped[int]
