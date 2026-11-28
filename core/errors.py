from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse


class AppError(Exception):
    status_code = 500
    default_details = "Internal error..."


class StyleNotFound(AppError):
    status_code = 404
    default_details = "Style with provided name not found..."


class HistoryEntryNotFound(AppError):
    status_code = 404
    default_details = "History entry with provided id not found..."


class HistoryIsFull(AppError):
    status_code = 409
    default_details = "Maximum limit of history entries reached..."


class DateNotFound(AppError):
    status_code = 404
    default_details = "Entries with provided date not found..."


class ModelConnectionNotFound(AppError):
    status_code = 404
    default_details = "Model with provided id not found..."


class LLMTimeoutError(AppError):
    status_code = 504
    default_details = "LLM service timed out..."


class LLMConnectionError(AppError):
    status_code = 502
    default_details = "LLM service unavailable..."


class LLMServiceError(AppError):
    status_code = 502
    default_details = "LLM service returned an error..."


async def app_exception_handler(request: Request, exc: Exception) -> JSONResponse:

    if not isinstance(exc, AppError):
        return JSONResponse(status_code=500, content={"details": "Internal error"})

    return JSONResponse(
        status_code=exc.status_code, content={"details": exc.default_details}
    )


def register_exception_handlers(app: FastAPI) -> None:
    app.add_exception_handler(AppError, app_exception_handler)
