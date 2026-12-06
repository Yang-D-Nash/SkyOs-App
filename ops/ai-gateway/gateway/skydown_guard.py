"""Skydown-Türsteher für den LiteLLM-Proxy.

Läuft vor jedem KI-Aufruf (async_pre_call_hook) und vor jedem einzelnen Anbieterversuch
(async_pre_call_deployment_hook, also auch bei Fallbacks):

1. Login-Pflicht: ohne Nutzer-ID ("user"-Feld, Firebase-UID) keine KI.
2. Harte 0-$-Sperre: Modellgruppen samt Fallbacks müssen ausdrücklich 0 $ kosten, sonst 403.
   Personenbilder: Quellbild ("image") nur über skydown-image-edit, dort Pflicht; Ersatz nur Gruppen mit Quellbild-Support.
3. Limits pro Nutzer aus limits.yaml (Tag: Chat/Bilder, Minute: alle Anfragen), Admin-IDs ausgenommen.
   Zähler liegen in Postgres (überleben Neustarts, atomar per INSERT … ON CONFLICT).
4. Kontingent schonen: Verlauf kürzen, max_tokens begrenzen.

Warum ein eigener Hook statt nur LiteLLM-Bordmitteln: LiteLLM begrenzt Endnutzer nur in Dollar
(max_budget) sowie per rpm/tpm. Bei Gratis-Modellen kostet jeder Aufruf 0 $, ein Dollar-Budget zählt
also nie hoch, und ein Limit "Anfragen pro Tag" gibt es nicht. Die Nutzer-ID kommt trotzdem über das
LiteLLM-Standardfeld "user" (End-User-Tracking, Kunden-Ansicht in der UI).
"""

from __future__ import annotations

import logging
import math
import os
import re
import time
from datetime import datetime, timedelta, timezone
from typing import Any

import yaml
from fastapi import HTTPException
from litellm.integrations.custom_logger import CustomLogger

log = logging.getLogger("skydown_guard")

_USER_ID = re.compile(r"^[A-Za-z0-9_.:-]{1,128}$")
_TABLE = "skydown_usage_counter"
_IMAGE_CALL_TYPES = {"image_generation", "aimage_generation"}
# Personenbilder: nur dieser Alias nimmt ein Quellbild ("image") an; Ersatzgruppen nur mit Quellbild-Support.
_EDIT_GROUP = "skydown-image-edit"
_DEFAULT_LIMITS: dict[str, Any] = {
    "timezone": "Europe/Berlin",
    "logged_in": {"chat_per_day": 30, "images_per_day": 5, "requests_per_minute": 5},
    "history": {"max_messages": 20, "max_input_tokens": 12000},
    "max_output_tokens": {"default": 1024, "ceiling": 4096},
    "refund_failed_requests": True,
}


def _deny(status: int, code: str, message: str, reset_at: datetime | None = None) -> HTTPException:
    detail: dict[str, Any] = {"error": message, "skydown_code": code}
    headers: dict[str, str] = {}
    if reset_at is not None:
        seconds = max(1, math.ceil((reset_at - datetime.now(timezone.utc)).total_seconds()))
        detail["reset_at"] = reset_at.astimezone(timezone.utc).isoformat()
        detail["retry_after_seconds"] = seconds
        headers["retry-after"] = str(seconds)
    return HTTPException(status_code=status, detail=detail, headers=headers or None)


def _is_explicit_zero(model_info: dict | None) -> bool:
    if not isinstance(model_info, dict):
        return False
    for key in ("input_cost_per_token", "output_cost_per_token"):
        value = model_info.get(key)
        if value is None or not isinstance(value, (int, float)) or value != 0:
            return False
    for key in ("input_cost_per_image", "output_cost_per_image", "input_cost_per_second",
                "output_cost_per_second", "input_cost_per_character", "output_cost_per_character"):
        value = model_info.get(key)
        if value is not None and value != 0:
            return False
    return True


class SkydownGuard(CustomLogger):
    def __init__(self) -> None:
        super().__init__()
        self._limits_path = os.environ.get("SKYDOWN_LIMITS_FILE", "/app/gateway/limits.yaml")
        self._limits: dict[str, Any] = dict(_DEFAULT_LIMITS)
        self._limits_mtime = -1.0
        self._limits_checked = 0.0
        self._table_ready = False
        self._last_cleanup = 0.0

    # ---------- Konfiguration ----------
    def limits(self) -> dict[str, Any]:
        now = time.monotonic()
        if now - self._limits_checked < 5:
            return self._limits
        self._limits_checked = now
        try:
            mtime = os.path.getmtime(self._limits_path)
            if mtime != self._limits_mtime:
                with open(self._limits_path, encoding="utf-8") as handle:
                    loaded = yaml.safe_load(handle) or {}
                merged = dict(_DEFAULT_LIMITS)
                for key, value in loaded.items():
                    if isinstance(value, dict) and isinstance(merged.get(key), dict):
                        merged[key] = {**merged[key], **value}
                    else:
                        merged[key] = value
                self._limits, self._limits_mtime = merged, mtime
                log.info("Skydown limits loaded: %s", merged.get("logged_in"))
        except Exception:  # Datei kaputt → letzte gültige Werte behalten
            log.exception("limits.yaml konnte nicht gelesen werden; letzte gültige Limits bleiben aktiv")
        return self._limits

    @staticmethod
    def admin_ids() -> set[str]:
        raw = os.environ.get("SKYDOWN_ADMIN_USER_IDS", "")
        return {part.strip() for part in raw.split(",") if part.strip()}

    def _tz(self):
        try:
            from zoneinfo import ZoneInfo
            return ZoneInfo(str(self.limits().get("timezone") or "Europe/Berlin"))
        except Exception:
            return timezone.utc

    # ---------- 0-$-Sperre ----------
    @staticmethod
    def _router():
        from litellm.proxy import proxy_server
        return getattr(proxy_server, "llm_router", None)

    def _group_chain(self, group: str) -> list[str]:
        chain = [group]
        router = self._router()
        for entry in (getattr(router, "fallbacks", None) or []):
            if isinstance(entry, dict) and group in entry:
                chain.extend(entry[group] or [])
        return chain

    def _assert_free(self, group: str) -> None:
        router = self._router()
        if router is None:
            raise _deny(503, "gateway_not_ready", "Die KI startet gerade. Bitte gleich nochmal versuchen.")
        for name in self._group_chain(group):
            deployments = [d for d in (router.model_list or []) if d.get("model_name") == name]
            if not deployments:
                continue  # unbekannte Gruppe: LiteLLM antwortet selbst mit 400
            for deployment in deployments:
                if not _is_explicit_zero(deployment.get("model_info")):
                    log.error("Blocked non-free model group %s (chain of %s)", name, group)
                    raise _deny(403, "model_not_free",
                                "Dieses KI-Modell ist nicht kostenlos und deshalb gesperrt.")

    # ---------- Personenbilder: nie Text-zu-Bild-Ersatz ----------
    def _edit_chain_only(self, group: str) -> bool:
        """Jede Gruppe der Kette existiert und besteht nur aus Deployments mit skydown_image_edit: true."""
        router = self._router()
        for name in self._group_chain(group):
            deployments = [d for d in (getattr(router, "model_list", None) or []) if d.get("model_name") == name]
            if not deployments:
                return False
            for deployment in deployments:
                info = deployment.get("model_info")
                if not (isinstance(info, dict) and info.get("skydown_image_edit") is True):
                    return False
        return True

    def _assert_edit_route(self, group, data: dict) -> None:
        extra = data.get("extra_body")
        has_image = bool(data.get("image")) or (isinstance(extra, dict) and bool(extra.get("image")))
        if group == _EDIT_GROUP:
            if not has_image:
                raise _deny(400, "image_required", "Für die Bildbearbeitung fehlt das Referenzbild.")
            if not self._edit_chain_only(group):
                log.error("Edit group %s has a fallback without source-image support", group)
                raise _deny(403, "edit_fallback_forbidden",
                            "Die Bildbearbeitung ist falsch eingerichtet und deshalb gesperrt.")
        elif has_image:
            raise _deny(400, "image_edit_route_required",
                        "Bilder mit Referenzfoto laufen nur über die Bildbearbeitung.")

    # ---------- Zähler (Postgres) ----------
    @staticmethod
    def _db():
        from litellm.proxy import proxy_server
        client = getattr(proxy_server, "prisma_client", None)
        return getattr(client, "db", None) if client is not None else None

    async def _ensure_table(self, db) -> None:
        if self._table_ready:
            return
        await db.execute_raw(
            f'CREATE TABLE IF NOT EXISTS {_TABLE} ('
            ' user_id TEXT NOT NULL, bucket TEXT NOT NULL, count INTEGER NOT NULL DEFAULT 0,'
            ' expires_at TIMESTAMPTZ NOT NULL, PRIMARY KEY (user_id, bucket))')
        self._table_ready = True

    async def _cleanup(self, db) -> None:
        if time.monotonic() - self._last_cleanup < 3600:
            return
        self._last_cleanup = time.monotonic()
        try:
            await db.execute_raw(f"DELETE FROM {_TABLE} WHERE expires_at < now()")
        except Exception:
            log.warning("Skydown counter cleanup failed", exc_info=True)

    @staticmethod
    async def _take(db, user_id: str, bucket: str, limit: int, expires_at: datetime) -> bool:
        rows = await db.query_raw(
            f"INSERT INTO {_TABLE} (user_id, bucket, count, expires_at) VALUES ($1, $2, 1, $4::timestamptz) "
            f"ON CONFLICT (user_id, bucket) DO UPDATE SET count = {_TABLE}.count + 1 "
            f"WHERE {_TABLE}.count < $3::int RETURNING count",
            user_id, bucket, int(limit), expires_at.isoformat())
        return bool(rows)

    @staticmethod
    async def _give_back(db, user_id: str, bucket: str) -> None:
        await db.execute_raw(
            f"UPDATE {_TABLE} SET count = count - 1 WHERE user_id = $1 AND bucket = $2 AND count > 0",
            user_id, bucket)

    async def _consume(self, user_id: str, is_image: bool) -> dict[str, Any]:
        limits = self.limits().get("logged_in") or {}
        per_day = int(limits.get("images_per_day" if is_image else "chat_per_day", 0))
        per_minute = int(limits.get("requests_per_minute", 0))
        db = self._db()
        if db is None:
            raise _deny(503, "gateway_unavailable",
                        "Die KI ist gerade kurz nicht erreichbar. Bitte versuch es gleich nochmal.")
        try:
            await self._ensure_table(db)
            await self._cleanup(db)
            tz = self._tz()
            now_local = datetime.now(tz)
            day_reset = (now_local + timedelta(days=1)).replace(hour=0, minute=0, second=0, microsecond=0)
            minute_reset = now_local.replace(second=0, microsecond=0) + timedelta(minutes=1)
            day_bucket = f"{'image' if is_image else 'chat'}:{now_local:%Y-%m-%d}"
            minute_bucket = f"minute:{now_local:%Y-%m-%dT%H:%M}"
            if not await self._take(db, user_id, day_bucket, per_day, day_reset + timedelta(days=1)):
                code = "daily_image_limit" if is_image else "daily_chat_limit"
                what = f"{per_day} Bilder" if is_image else f"{per_day} KI-Nachrichten"
                raise _deny(429, code,
                            f"Du hast dein Tageslimit von {what} erreicht. "
                            f"Ab {day_reset:%H:%M} Uhr geht es wieder.", day_reset)
            if not await self._take(db, user_id, minute_bucket, per_minute, minute_reset + timedelta(minutes=1)):
                await self._give_back(db, user_id, day_bucket)
                raise _deny(429, "minute_limit",
                            "Kurz durchatmen: Höchstens "
                            f"{per_minute} KI-Anfragen pro Minute. Gleich geht es weiter.", minute_reset)
            return {"user_id": user_id, "day_bucket": day_bucket}
        except HTTPException:
            raise
        except Exception:
            log.exception("Skydown counter failed")
            raise _deny(503, "gateway_unavailable",
                        "Die KI ist gerade kurz nicht erreichbar. Bitte versuch es gleich nochmal.")

    # ---------- Kontingent schonen ----------
    def _shrink(self, data: dict) -> None:
        cfg = self.limits()
        out_cfg = cfg.get("max_output_tokens") or {}
        ceiling = int(out_cfg.get("ceiling", 4096))
        requested = data.get("max_tokens") or data.get("max_completion_tokens")
        if not isinstance(requested, int) or requested <= 0:
            requested = int(out_cfg.get("default", 1024))
        data.pop("max_completion_tokens", None)
        data["max_tokens"] = min(requested, ceiling)

        messages = data.get("messages")
        if not isinstance(messages, list) or not messages:
            return
        hist = cfg.get("history") or {}
        max_messages = int(hist.get("max_messages", 20))
        max_tokens = int(hist.get("max_input_tokens", 12000))
        system = [m for m in messages if isinstance(m, dict) and m.get("role") == "system"]
        rest = [m for m in messages if not (isinstance(m, dict) and m.get("role") == "system")]
        rest = rest[-max_messages:] if max_messages > 0 else rest

        def tokens(items: list) -> int:
            total = 0
            for item in items:
                content = item.get("content") if isinstance(item, dict) else None
                if isinstance(content, str):
                    total += len(content)
                elif isinstance(content, list):
                    total += sum(len(part.get("text", "")) for part in content if isinstance(part, dict))
            return total // 4

        while len(rest) > 1 and tokens(system + rest) > max_tokens:
            rest.pop(0)
        if len(system) + len(rest) != len(messages):
            data["messages"] = system + rest

    @staticmethod
    def _marked_unlimited(data: dict) -> bool:
        # Owner/Crew (Kontingentmodell owner_unlimited/internal_team) markieren die Functions serverseitig.
        # Vertrauenswürdig, weil nur der Server einen Gateway-Key hat; Login- und 0-$-Prüfung gelten trotzdem.
        meta = data.get("metadata")
        if not isinstance(meta, dict):
            return False
        nested = meta.get("requester_metadata")
        return meta.get("skydown_unlimited") is True or (
            isinstance(nested, dict) and nested.get("skydown_unlimited") is True)

    # ---------- LiteLLM-Hooks ----------
    async def async_pre_call_hook(self, user_api_key_dict, cache, data: dict, call_type):
        group = data.get("model")
        if isinstance(group, str) and group:
            self._assert_free(group)
        self._assert_edit_route(group, data)

        user_id = data.get("user")
        if not isinstance(user_id, str) or not _USER_ID.match(user_id.strip()):
            raise _deny(401, "login_required", "Bitte melde dich an, um die KI zu nutzen.")
        user_id = user_id.strip()
        data["user"] = user_id

        is_image = str(call_type) in _IMAGE_CALL_TYPES or (isinstance(group, str) and "image" in group)
        if not is_image:
            self._shrink(data)
        if user_id in self.admin_ids() or self._marked_unlimited(data):
            return data
        counted = await self._consume(user_id, is_image)
        metadata = data.get("metadata")
        if not isinstance(metadata, dict):
            metadata = {}
            data["metadata"] = metadata
        metadata["skydown_counted"] = counted
        return data

    async def async_pre_call_deployment_hook(self, kwargs: dict, call_type):
        # Zweite Sicherung pro Anbieterversuch (auch Fallbacks): Preise der gewählten Deployment prüfen.
        model_info = kwargs.get("model_info")
        if model_info is None:
            for key in ("litellm_metadata", "metadata"):
                meta = kwargs.get(key)
                if isinstance(meta, dict) and isinstance(meta.get("model_info"), dict):
                    model_info = meta["model_info"]
                    break
        if model_info is not None and not _is_explicit_zero(model_info):
            log.error("Blocked non-free deployment %s", kwargs.get("model"))
            raise _deny(403, "model_not_free", "Dieses KI-Modell ist nicht kostenlos und deshalb gesperrt.")
        # Quellbild nur an Deployments, die ausdrücklich für Bildbearbeitung eingetragen sind.
        if kwargs.get("image") and not (isinstance(model_info, dict) and model_info.get("skydown_image_edit") is True):
            log.error("Blocked source image on non-edit deployment %s", kwargs.get("model"))
            raise _deny(403, "image_edit_route_required",
                        "Bilder mit Referenzfoto laufen nur über die Bildbearbeitung.")
        return None

    async def async_post_call_failure_hook(self, request_data: dict, original_exception: Exception,
                                           user_api_key_dict, traceback_str: str | None = None):
        if isinstance(original_exception, HTTPException):
            return None  # eigene Ablehnung: nichts gezählt bzw. schon zurückgegeben
        if not self.limits().get("refund_failed_requests", True):
            return None
        counted = (request_data.get("metadata") or {}).get("skydown_counted")
        if not isinstance(counted, dict) or counted.get("refunded"):
            return None
        counted["refunded"] = True
        db = self._db()
        if db is not None:
            try:
                await self._give_back(db, counted["user_id"], counted["day_bucket"])
            except Exception:
                log.warning("Skydown refund failed", exc_info=True)
        return None


guard = SkydownGuard()
