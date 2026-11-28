from pydantic import BaseModel
from shared.types import NonEmptyStr, HttpUrl, TimeOut


class TextGenerate(BaseModel):
    raw_text: NonEmptyStr
    style: NonEmptyStr
    style_description: NonEmptyStr
    base_url: HttpUrl
    model_name: NonEmptyStr
    timeout: TimeOut
