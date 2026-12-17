"""Роутер основного сервиса."""

from datetime import date

from fastapi import APIRouter, Depends, Query
from shared.types import PositiveInt
from sqlalchemy.ext.asyncio import AsyncSession

from client import LLMClient
from repository import Repository
from schemas import (
    DraftUpdate,
    HistoryEntryCreate,
    HistoryEntryGet,
    ModelConnectionCreate,
    ModelConnectionGet,
    ModelConnectionUpdate,
    StyleEntryGet,
    TextProcess,
)
from shared.schemas import TextGenerate
from deps import get_llm_client, get_session
from config import settings


router = APIRouter()


@router.post("/process")
async def process(
    payload: TextProcess,
    session: AsyncSession = Depends(get_session),
    llm_client: LLMClient = Depends(get_llm_client),
) -> str:
    """Переработать текст в выбранном стиле через LLM-сервис.

    Args:
        payload (TextProcess): Исходный текст, id подключения модели и стиль.
        session (AsyncSession): Сессия БД.
        llm_client (LLMClient): HTTP-клиент LLM-сервиса.

    Returns:
        str: Переработанный текст.
    """
    repo = Repository(session)

    conn = await repo.get_model_connection(payload.model_connection_id)
    style_entry = await repo.get_style(payload.style)

    llm_payload = TextGenerate(
        raw_text=payload.raw_text,
        style=style_entry.style,
        style_description=style_entry.description,
        model_name=conn.model_name,
        base_url=conn.base_url,
        timeout=conn.timeout,
    )

    return await llm_client.generate(llm_payload)


@router.post("/history/add")
async def add_to_history(
    entry: HistoryEntryCreate, session: AsyncSession = Depends(get_session)
) -> int:
    """Добавить запись в историю преобразований.

    Args:
        entry (HistoryEntryCreate): Исходный текст, стиль, результат, дата.
        session (AsyncSession): Сессия БД.

    Returns:
        int: id созданной записи истории.
    """
    repo = Repository(session)
    new_entry_id = await repo.add_to_history(entry)
    return new_entry_id


@router.post("/models/add")
async def add_model_connection(
    con: ModelConnectionCreate, session: AsyncSession = Depends(get_session)
) -> int:
    """Добавить подключение к LLM-модели.

    Args:
        con (ModelConnectionCreate): Параметры подключения к модели.
        session (AsyncSession): Сессия БД.

    Returns:
        int: id созданного подключения.
    """
    repo = Repository(session)
    new_entry_id = await repo.add_model_connection(con)
    return new_entry_id


@router.get("/history")
async def get_history(
    limit: int = Query(1000, gt=0),
    offset: int = Query(0, ge=0),
    session: AsyncSession = Depends(get_session),
) -> list[HistoryEntryGet]:
    """Получить историю преобразований с пагинацией.

    Args:
        limit (int): Максимум записей, по умолчанию 1000.
        offset (int): Смещение, по умолчанию 0.
        session (AsyncSession): Сессия БД.

    Returns:
        list[HistoryEntryGet]: Список записей истории.
    """
    repo = Repository(session)
    history_entries = await repo.get_history(limit, offset)
    print("HISTORY API — количество:", len(history_entries))
    print("HISTORY API — ID:", [entry.id for entry in history_entries])
    return history_entries


@router.get("/styles")
async def get_styles(
    session: AsyncSession = Depends(get_session),
) -> list[StyleEntryGet]:
    """Получить список доступных стилей.

    Args:
        session (AsyncSession): Сессия БД.

    Returns:
        list[StyleEntryGet]: Стили.
    """
    repo = Repository(session)
    styles = await repo.get_styles()
    return styles


@router.get("/models/context")
async def get_max_context() -> int:
    """Вернуть максимально допустимую длину входного текста.

    Returns:
        int: Максимальная длина текста из настроек приложения.
    """
    max_context = settings.max_text_length
    return max_context


@router.get("/health")
async def health():
    """Проверка работоспособности сервиса (health-check).

    Returns:
        dict: {"status": "ok"} при успешном ответе.
    """
    return {"status": "ok"}


@router.get("/models")
async def get_model_connections(
    session: AsyncSession = Depends(get_session),
) -> list[ModelConnectionGet]:
    """Получить список подключений к LLM-моделям.

    Args:
        session (AsyncSession): Сессия БД.

    Returns:
        list[ModelConnectionGet]: Сохранённые подключения моделей.
    """
    repo = Repository(session)
    models = await repo.get_model_connections()
    return models


@router.patch("/history/update/draft")
async def update_draft(
    changes: DraftUpdate, session: AsyncSession = Depends(get_session)
) -> None:
    """Обновить черновик записи истории.

    Args:
        changes (DraftUpdate): id записи и новые значения полей черновика.
        session (AsyncSession): Сессия БД.

    Returns:
        None.
    """
    repo = Repository(session)
    await repo.update_draft(changes)


@router.patch("/models/update")
async def update_model_connection(
    changes: ModelConnectionUpdate, session: AsyncSession = Depends(get_session)
) -> None:
    """Обновить настройки подключения к LLM-модели.

    Args:
        changes (ModelConnectionUpdate): id подключения и новые значения полей.
        session (AsyncSession): Сессия БД.

    Returns:
        None.
    """
    repo = Repository(session)
    await repo.update_model_connection(changes)


@router.delete("/history/delete/entry/{entry_id}")
async def delete_history_entry(
    entry_id: PositiveInt, session: AsyncSession = Depends(get_session)
) -> HistoryEntryGet:
    """Удалить одну запись истории по id.

    Args:
        entry_id (PositiveInt): Положительный id записи.
        session (AsyncSession): Сессия БД.

    Returns:
        HistoryEntryGet: Удалённая запись.
    """
    repo = Repository(session)
    removed_entry = await repo.delete_history_entry(entry_id)
    return removed_entry


@router.delete("/history/delete/all")
async def clear_history(session: AsyncSession = Depends(get_session)) -> int:
    """Очистить всю историю преобразований.

    Args:
        session (AsyncSession): Сессия БД.

    Returns:
        int: Количество удалённых записей.
    """
    repo = Repository(session)
    removed_total = await repo.clear_history()
    return removed_total


@router.delete("/history/delete/by_date")
async def delete_history_entry_by_date(
    day: date, session: AsyncSession = Depends(get_session)
) -> int:
    """Удалить записи истории за указанную дату.

    Args:
        day (date): Дата в query-параметре.
        session (AsyncSession): Сессия БД.

    Returns:
        int: Количество удалённых записей за эту дату.
    """
    repo = Repository(session)
    removed_total = await repo.delete_history_entries_by_date(day)
    return removed_total


@router.delete("/history/draft/delete")
async def delete_drafts(session: AsyncSession = Depends(get_session)) -> int:
    """Удалить все черновики из истории.

    Args:
        session (AsyncSession): Сессия БД.

    Returns:
        int: Количество удалённых черновиков.
    """
    repo = Repository(session)
    removed_total = await repo.delete_drafts()
    return removed_total


@router.delete("/models/delete/entry/{entry_id}")
async def delete_model_connection(
    entry_id: PositiveInt, session: AsyncSession = Depends(get_session)
) -> ModelConnectionGet:
    """Удалить подключение к LLM-модели по id.

    Args:
        entry_id (PositiveInt): Положительный id подключения (path-параметр).
        session (AsyncSession): Сессия БД.

    Returns:
        ModelConnectionGet: Удалённое подключение.
    """
    repo = Repository(session)
    removed_entry = await repo.delete_model_connection(entry_id)
    return removed_entry
