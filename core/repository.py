from datetime import datetime, date, timedelta, timezone, time

from sqlalchemy import delete, select, update, func

from database import History, Models, Styles
from sqlalchemy.ext.asyncio import AsyncSession
from errors import HistoryEntryNotFound, HistoryIsFull, ModelConnectionNotFound, StyleNotFound
from schemas import (
    DraftUpdate,
    HistoryEntryCreate,
    HistoryEntryGet,
    ModelConnectionCreate,
    ModelConnectionGet,
    ModelConnectionUpdate,
    StyleEntryGet,
)
from config import settings


class Repository:
    def __init__(self, session: AsyncSession) -> None:
        self.session = session

    async def add_to_history(self, entry: HistoryEntryCreate) -> int:
        stmt = (select(func.count()).select_from(History))
        entries_total = await self.session.scalar(stmt)
        if (entries_total is not None and entries_total >= settings.max_history_entries):
            raise HistoryIsFull

        new_entry = History(
            raw_text=entry.raw_text,
            processed_text=entry.processed_text,
            style=entry.style,
            date=datetime.now(timezone.utc),
            draft=entry.draft,
        )
        self.session.add(new_entry)
        await self.session.flush()
        new_entry_id = new_entry.id
        await self.session.commit()

        return new_entry_id

    async def add_model_connection(self, con: ModelConnectionCreate) -> int:
        new_model_con = Models(
            model_name=con.model_name, base_url=str(con.base_url), timeout=con.timeout
        )
        self.session.add(new_model_con)
        await self.session.flush()
        new_model_con_id = new_model_con.id
        await self.session.commit()

        return new_model_con_id

    async def get_history(self, limit: int, offset: int) -> list[HistoryEntryGet]:
        stmt = (
            select(History)
            .order_by(History.date.desc())
            .limit(limit)
            .offset(offset)
        )
        entries = await self.session.scalars(stmt)
        return [HistoryEntryGet.model_validate(entry) for entry in entries]

    async def get_styles(self) -> list[StyleEntryGet]:
        stmt = select(Styles)
        entries = await self.session.scalars(stmt)
        return [StyleEntryGet.model_validate(entry) for entry in entries]

    async def get_style(self, style_name: str) -> StyleEntryGet:
        entry = await self.session.get(Styles, style_name)

        if entry is None:
            raise StyleNotFound

        return StyleEntryGet.model_validate(entry)

    async def get_model_connections(self) -> list[ModelConnectionGet]:
        stmt = select(Models)
        entries = await self.session.scalars(stmt)
        return [ModelConnectionGet.model_validate(entry) for entry in entries]

    async def get_model_connection(
        self, model_conn_id: int
    ) -> ModelConnectionGet:
        conn = await self.session.get(Models, model_conn_id)
        return ModelConnectionGet.model_validate(conn)

    async def update_draft(self, changes: DraftUpdate) -> None:
        values = changes.model_dump(exclude_unset=True, exclude={"id"})

        if values.get("processed_text") is not None:
            values["draft"] = False
            values["date"] = datetime.now(timezone.utc)

        stmt = (
            update(History)
            .where(History.id == changes.id)
            .values(**values)
            .returning(History.id)
        )
        result = await self.session.execute(stmt)

        if result.scalar_one_or_none() is None:
            raise HistoryEntryNotFound

        await self.session.commit()

    async def update_model_connection(self, changes: ModelConnectionUpdate) -> None:
        values = changes.model_dump(exclude_unset=True, exclude={"id"}, mode="json")
        stmt = (
            update(Models)
            .where(Models.id == changes.id)
            .values(**values)
            .returning(Models.id)
        )
        result = await self.session.execute(stmt)

        if result.scalar_one_or_none() is None:
            raise ModelConnectionNotFound

        await self.session.commit()

    async def delete_history_entry(self, entry_id: int) -> HistoryEntryGet:
        entry_to_delete = await self.session.get(History, entry_id)

        if entry_to_delete is None:
            raise HistoryEntryNotFound

        deleted_entry = HistoryEntryGet.model_validate(entry_to_delete)

        await self.session.delete(entry_to_delete)
        await self.session.commit()

        return deleted_entry

    async def clear_history(self) -> int:
        stmt = delete(History).returning(History.id)
        result = await self.session.execute(stmt)
        deleted_entries_ids = result.scalars().all()
        await self.session.commit()
        return len(deleted_entries_ids)

    async def delete_history_entries_by_date(self, day: date) -> int:
        start = datetime.combine(day, time.min, tzinfo=timezone.utc)
        end = start + timedelta(days=1)
        stmt = (
            delete(History)
            .where(History.date >= start, History.date < end)
            .returning(History.id)
        )
        result = await self.session.execute(stmt)
        deleted_entries_ids = result.scalars().all()
        await self.session.commit()
        return len(deleted_entries_ids)

    async def delete_drafts(self) -> int:
        stmt = delete(History).where(History.draft == True).returning(History.id)
        result = await self.session.execute(stmt)
        deleted_entries_ids = result.scalars().all()
        await self.session.commit()
        return len(deleted_entries_ids)

    async def delete_model_connection(
        self, entry_id: int
    ) -> ModelConnectionGet:
        entry_to_delete = await self.session.get(Models, entry_id)

        if entry_to_delete is None:
            raise ModelConnectionNotFound

        deleted_entry = ModelConnectionGet.model_validate(entry_to_delete)

        await self.session.delete(entry_to_delete)
        await self.session.commit()

        return deleted_entry
