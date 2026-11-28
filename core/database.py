from datetime import datetime

from sqlalchemy import DateTime, ForeignKey
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column


class Base(DeclarativeBase):
    pass


class History(Base):
    __tablename__ = "history"

    id: Mapped[int] = mapped_column(primary_key=True)
    raw_text: Mapped[str]
    processed_text: Mapped[str | None]
    style: Mapped[str] = mapped_column(ForeignKey("styles.style"))
    date: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    draft: Mapped[bool]


class Styles(Base):
    __tablename__ = "styles"

    style: Mapped[str] = mapped_column(primary_key=True)
    description: Mapped[str | None]


class Models(Base):
    __tablename__ = "models"

    id: Mapped[int] = mapped_column(primary_key=True)
    model_name: Mapped[str]
    base_url: Mapped[str]
    timeout: Mapped[int]
