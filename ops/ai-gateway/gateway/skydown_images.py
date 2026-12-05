"""Kostenlose Bild-Notfall-Anbieter, die LiteLLM nicht selbst anbietet.

- skydownfree/cloudflare-flux-1-schnell: Cloudflare Workers AI REST (/ai/run), Workers Free Plan.
  Über dem Gratis-Tageskontingent antwortet Cloudflare auf dem Free Plan mit Fehler, nie mit Rechnung.
- skydownfree/pollinations: Pollinations Classic (image.pollinations.ai), ohne Key, best effort.
  Den kostenpflichtigen Weg (x402 / Pollen) nutzen wir nicht; bei 402 gilt der Anbieter als ausgefallen.

Beide liefern b64_json zurück wie die OpenAI-Bild-API.
"""

from __future__ import annotations

import base64
import os
import random
import time
from urllib.parse import quote

import httpx
from litellm.llms.custom_llm import CustomLLM, CustomLLMError
from litellm.types.utils import ImageObject, ImageResponse

_MAX_BYTES = 8 * 1024 * 1024
_CF_MODEL = "@cf/black-forest-labs/flux-1-schnell"


def _timeout(value) -> float:
    try:
        return float(value) if value else 90.0
    except (TypeError, ValueError):
        return 90.0


class SkydownFreeImages(CustomLLM):
    async def aimage_generation(self, model, prompt, model_response, api_key, api_base, optional_params,
                                logging_obj, timeout=None, client=None) -> ImageResponse:
        if not isinstance(prompt, str) or not prompt.strip():
            raise CustomLLMError(status_code=400, message="prompt missing")
        name = str(model).split("/", 1)[-1]
        if name.startswith("cloudflare-flux"):
            image = await self._cloudflare(prompt, api_key, _timeout(timeout))
        elif name == "pollinations":
            image = await self._pollinations(prompt, _timeout(timeout))
        else:
            raise CustomLLMError(status_code=400, message=f"unknown skydownfree model {name}")
        response = model_response if isinstance(model_response, ImageResponse) else ImageResponse()
        response.created = int(time.time())
        response.data = [ImageObject(b64_json=image)]
        return response

    def image_generation(self, *args, **kwargs):
        raise CustomLLMError(status_code=400, message="sync image generation not supported")

    @staticmethod
    async def _cloudflare(prompt: str, api_key: str | None, timeout: float) -> str:
        account = os.environ.get("CLOUDFLARE_ACCOUNT_ID", "").strip()
        if not account or not api_key:
            raise CustomLLMError(status_code=401, message="cloudflare credentials missing")
        url = f"https://api.cloudflare.com/client/v4/accounts/{account}/ai/run/{_CF_MODEL}"
        async with httpx.AsyncClient(timeout=timeout) as http:
            res = await http.post(url, headers={"Authorization": f"Bearer {api_key}"},
                                  json={"prompt": prompt[:2048], "steps": 4})
        if res.status_code != 200:
            raise CustomLLMError(status_code=res.status_code, message=f"cloudflare image http {res.status_code}")
        payload = res.json()
        image = (payload.get("result") or {}).get("image") if isinstance(payload, dict) else None
        if not isinstance(image, str) or not image:
            raise CustomLLMError(status_code=502, message="cloudflare image empty")
        if len(image) * 3 // 4 > _MAX_BYTES:
            raise CustomLLMError(status_code=502, message="cloudflare image too large")
        return image

    @staticmethod
    async def _pollinations(prompt: str, timeout: float) -> str:
        url = (f"https://image.pollinations.ai/prompt/{quote(prompt[:1500], safe='')}"
               f"?width=768&height=768&safe=true&seed={random.randint(1, 2_000_000_000)}")
        async with httpx.AsyncClient(timeout=timeout, follow_redirects=True) as http:
            res = await http.get(url)
        if res.status_code != 200:
            # 402 = anonymes Limit erreicht; wir zahlen nie, also wie Ausfall behandeln.
            raise CustomLLMError(status_code=429 if res.status_code == 402 else res.status_code,
                                 message=f"pollinations http {res.status_code}")
        if not res.headers.get("content-type", "").startswith("image/"):
            raise CustomLLMError(status_code=502, message="pollinations returned no image")
        if not res.content or len(res.content) > _MAX_BYTES:
            raise CustomLLMError(status_code=502, message="pollinations image size invalid")
        return base64.b64encode(res.content).decode("ascii")


free_image_handler = SkydownFreeImages()
