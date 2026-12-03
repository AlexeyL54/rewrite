from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse
from starlette import status


class AppError(Exception):
    status_code = status.HTTP_500_INTERNAL_SERVER_ERROR
    default_details = "Internal error..."


class TimeLimitReached(AppError):
    status_code = status.HTTP_504_GATEWAY_TIMEOUT
    default_details = "Time limit reached..."


class ModelConnectionFailed(AppError):
    status_code = status.HTTP_502_BAD_GATEWAY
    default_details = "Model connection failed..."


class ModelRequestFailed(AppError):
    status_code = status.HTTP_502_BAD_GATEWAY
    default_details = "Model rejected the request..."

    def __init__(self, detail: str | None = None):
        self.default_details = detail or self.default_details
        super().__init__(self.default_details)


class ModelResponseInvalid(AppError):
    status_code = status.HTTP_502_BAD_GATEWAY
    default_details = "Model response invalid..."


class RawTextIsTooShort(AppError):
    status_code = status.HTTP_422_UNPROCESSABLE_CONTENT
    default_details = "Raw text is too short..."


class RawTextIsTooLong(AppError):
    status_code = status.HTTP_422_UNPROCESSABLE_CONTENT
    default_details = "Raw text is too long..."


async def app_exception_handler(request: Request, exc: Exception) -> JSONResponse:
    if not isinstance(exc, AppError):
        return JSONResponse(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            content={"details": "Internal error"},
        )
    return JSONResponse(
        status_code=exc.status_code,
        content={"details": exc.default_details},
    )


def register_exception_handlers(app: FastAPI) -> None:
    app.add_exception_handler(AppError, app_exception_handler)
