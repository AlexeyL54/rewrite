import httpx
from shared.schemas import TextGenerate

from errors import LLMConnectionError, LLMServiceError, LLMTimeoutError


class LLMClient:
    def __init__(self, client: httpx.AsyncClient) -> None:
        self.client = client

    async def generate(self, payload: TextGenerate) -> str:
        try:
            response = await self.client.post(
                "/generate",
                json=payload.model_dump(mode="json"),
                timeout=payload.timeout + 10,
            )
            response.raise_for_status()
        except httpx.TimeoutException:
            raise LLMTimeoutError
        except httpx.ConnectError:
            raise LLMConnectionError
        except httpx.HTTPStatusError as e:
            if e.response.status_code == 504:
                raise LLMTimeoutError from e
            raise LLMServiceError from e

        return response.json()
