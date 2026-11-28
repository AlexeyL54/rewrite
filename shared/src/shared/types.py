from typing import Annotated
from pydantic import AnyHttpUrl, Field

NonEmptyStr = Annotated[str, Field(min_length=1)]
PositiveInt = Annotated[int, Field(gt=0)]
NonNegativeInt = Annotated[int, Field(ge=0)]
TimeOut = Annotated[int, Field(gt=0, le=120)]
HttpUrl = AnyHttpUrl
