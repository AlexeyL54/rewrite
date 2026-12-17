"""Зависимости FastAPI для инъекции сессии БД и LLM-клиента."""

from typing import AsyncGenerator

from fastapi import Request
import httpx
from sqlalchemy.ext.asyncio import AsyncSession


def get_llm_client(request: Request) -> httpx.AsyncClient:
    """Получить HTTP-клиент LLM-сервиса из состояния приложения.

    Args:
        request (Request): Запрос FastAPI.

    Returns:
        Экземпляр httpx.AsyncClient.
    """
    return request.app.state.llm_client


async def get_session(request: Request) -> AsyncGenerator[AsyncSession, None]:
    """Получить и закрыть сессию БД на каждый запрос.

    Args:
        request (Request): Запрос FastAPI.

    Yields:
        Асинхронная сессия SQLAlchemy.
    """
    factory = request.app.state.session_factory
    async with factory() as session:
        yield session
