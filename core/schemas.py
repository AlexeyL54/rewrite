from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field
from shared.types import HttpUrl, NonEmptyStr, PositiveInt, TimeOut


class TextProcess(BaseModel):
    raw_text: NonEmptyStr
    style: NonEmptyStr
    model_connection_id: int = Field(gt=0)


class HistoryEntryCreate(BaseModel):
    raw_text: NonEmptyStr
    processed_text: NonEmptyStr | None = None
    style: NonEmptyStr
    draft: bool


class HistoryEntryGet(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    raw_text: str
    processed_text: str | None = None
    style: str
    draft: bool
    date: datetime


class DraftUpdate(BaseModel):
    id: PositiveInt
    processed_text: NonEmptyStr | None = None
    raw_text: NonEmptyStr | None = None
    style: NonEmptyStr | None = None


class ModelConnectionCreate(BaseModel):
    model_name: NonEmptyStr
    base_url: HttpUrl
    timeout: TimeOut


class ModelConnectionUpdate(BaseModel):
    id: int = Field(gt=0)
    model_name: NonEmptyStr | None = None
    base_url: HttpUrl | None = None
    timeout: TimeOut | None = None


class ModelConnectionGet(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    model_name: str
    base_url: HttpUrl
    timeout: int


class StyleEntryGet(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    style: str
    description: str
