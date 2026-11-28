from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from database import Styles

DEFAULT_STYLES = [
    {
        "style": "business",
        "description": "Официально-деловой, без разговорных выражений",
    },
    {
        "style": "friendly",
        "description": "Дружелюбный, тёплый, с разговорными оборотами",
    },
    {
        "style": "neutral",
        "description": "Нейтральный, информативный, без эмоциональной окраски",
    },
]


async def seed_styles(session: AsyncSession) -> None:
    smtm = select(Styles.style).limit(1)
    existing = await session.scalar(smtm)

    if existing is not None:
        return

    for item in DEFAULT_STYLES:
        session.add(Styles(style=item["style"], description=item["description"]))

    await session.commit()
