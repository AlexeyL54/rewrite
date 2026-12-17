"""Заполнение таблиц записями по умолчанию."""

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from database import Styles

DEFAULT_STYLES = [
    {
        "style": "Деловой",
        "description": "Официально-деловой, без разговорных выражений",
    },
    {
        "style": "Разговорный",
        "description": "Дружелюбный, тёплый, с разговорными оборотами",
    },
    {
        "style": "Нейтральный",
        "description": "Нейтральный, информативный, без эмоциональной окраски",
    },
]


async def seed_styles(session: AsyncSession) -> None:
    """Заполнить таблицу стилями по умолчанию

    Args:
        session (AsyncSession): экземпляр асинхронной сессии
    """
    smtm = select(Styles.style).limit(1)
    existing = await session.scalar(smtm)

    if existing is not None:
        return

    for item in DEFAULT_STYLES:
        session.add(Styles(style=item["style"], description=item["description"]))

    await session.commit()
