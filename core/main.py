"""Точка входа ядра приложения с управлением жизненным циклом."""

from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import httpx
from sqlalchemy.ext.asyncio import create_async_engine
from sqlalchemy.ext.asyncio.session import async_sessionmaker

from client import LLMClient
from config import settings
from errors import register_exception_handlers
from seed import seed_styles
from database import Base
from router import router as app_router


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Инициализация БД, LLM-клиента, создание таблиц и засев стилей.

    Args:
        app: Экземпляр FastAPI.
    """
    engine = create_async_engine(settings.database_url, echo=False)
    app.state.engine = engine

    app.state.session_factory = async_sessionmaker(engine, expire_on_commit=False)

    llm_http_client = httpx.AsyncClient(
        base_url=settings.base_url, timeout=httpx.Timeout(60, connect=0.5)
    )
    app.state.llm_client = LLMClient(llm_http_client)

    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)

    async with app.state.session_factory() as session:
        await seed_styles(session)

    yield
    await engine.dispose()


app = FastAPI(lifespan=lifespan)
app.include_router(app_router)
register_exception_handlers(app)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.allowed_origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


def main():
    """Точка входа для запуска через `python -m core.main` (заглушка)."""
    pass


if __name__ == "__main__":
    main()
