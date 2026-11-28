from typing import AsyncGenerator

from fastapi import Request
import httpx
from sqlalchemy.ext.asyncio import AsyncSession


def get_llm_client(request: Request) -> httpx.AsyncClient:
    return request.app.state.llm_client


async def get_session(request: Request) -> AsyncGenerator[AsyncSession, None]:
    factory = request.app.state.session_factory
    async with factory() as session:
        yield session
