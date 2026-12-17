"""Точка входа приложения."""

from fastapi import FastAPI
from errors import register_exception_handlers
from router import router as app_router

app = FastAPI()
app.include_router(app_router)
register_exception_handlers(app)


def main():
    print("Hello from llm!")


if __name__ == "__main__":
    main()
