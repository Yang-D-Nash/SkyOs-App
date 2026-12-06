"""Godai: lokale Personenbild-Bearbeitung (FLUX.2 Klein 4B über mflux) auf dem Mac.

OpenAI-kompatibel: POST /v1/images/generations mit "prompt" und "image" (data:-URL) → {"data":[{"b64_json"}]}.
Nur für den Gateway-Alias skydown-image-edit gedacht; ohne Referenzbild wird abgelehnt.

- Bindet nur an 127.0.0.1. Der LiteLLM-Container erreicht den Dienst über host.docker.internal (Colima).
- Bearer-Token Pflicht (GODAI_LOCAL_TOKEN, mindestens 32 Zeichen). Der Token wird nie geloggt.
- Das Modell (~11 GB) wird pro Auftrag frisch von Yotta geladen (~4 s) und danach sofort entladen
  (GODAI_IDLE_UNLOAD_SECONDS=0, Standard). Gemessen auf dem 16-GB-Mac: Ein dauerhaft geladenes Modell wird zwischen
  den Aufträgen ausgelagert und braucht dann ~100 s pro Bild statt ~45 s. Im Leerlauf belegt der Dienst keinen Speicher.
- Ein Auftrag zur Zeit. Ist der Dienst belegt, antwortet er sofort mit 503. LiteLLM nimmt dann den nächsten
  Personenbild-Anbieter derselben Gruppe (ebenfalls Bildbearbeitung, nie Text-zu-Bild).
- Prompts, Referenzbilder und Ergebnisse werden weder gespeichert noch geloggt.
"""
import base64
import binascii
import gc
import hmac
import io
import json
import os
import threading
import time
from concurrent.futures import ThreadPoolExecutor
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

from PIL import Image, UnidentifiedImageError

MODEL_NAME = "godai-flux-local"
MODEL_DIR = Path(os.environ.get("GODAI_MODEL_DIR", "/Volumes/Yotta/Godai Lokal/Modelle/FLUX.2 Klein 4B"))
PORT = int(os.environ.get("GODAI_LOCAL_PORT", "8765"))
SIZE = int(os.environ.get("GODAI_IMAGE_SIZE", "512"))
STEPS = int(os.environ.get("GODAI_STEPS", "4"))
IDLE_UNLOAD_SECONDS = int(os.environ.get("GODAI_IDLE_UNLOAD_SECONDS", "0"))
TOKEN = os.environ.get("GODAI_LOCAL_TOKEN", "")
MAX_BODY = 9 * 1024 * 1024
MAX_PROMPT = 4000
Image.MAX_IMAGE_PIXELS = 16_000_000

if len(TOKEN) < 32:
    raise SystemExit("GODAI_LOCAL_TOKEN fehlt oder ist kürzer als 32 Zeichen")
if SIZE % 64 or not 256 <= SIZE <= 1024:
    raise SystemExit("GODAI_IMAGE_SIZE muss ein Vielfaches von 64 zwischen 256 und 1024 sein")


class ModelHolder:
    """Lädt das Modell bei Bedarf, führt Aufträge nacheinander aus und entlädt im Leerlauf.

    MLX bindet Streams an den Thread, der das Modell lädt. Deshalb laufen Laden, Generieren und Entladen
    ausschließlich im einen Worker-Thread des Executors; die HTTP-Threads warten nur auf das Ergebnis.
    """

    def __init__(self):
        self._worker = ThreadPoolExecutor(max_workers=1, thread_name_prefix="godai-mlx")
        self._slot = threading.Lock()  # ein Auftrag (laufend oder wartend) zur Zeit
        self._model = None
        self._last_used = time.monotonic()

    def _load(self):
        from mflux.models.common.vae.tiling_config import TilingConfig
        from mflux.models.flux2.variants.edit.flux2_klein_edit import Flux2KleinEdit

        model = Flux2KleinEdit(model_path=str(MODEL_DIR))
        # Gleiche Sparmaßnahmen wie im lokalen Abnahmetest (MLX-Spitze ~6 GiB bei 512 px).
        model.text_encoder.layers = model.text_encoder.layers[:27]
        model.tiling_config = TilingConfig(vae_decode_tile_size=256)
        return model

    def _run(self, prompt, reference):
        try:
            if self._model is None:
                started = time.monotonic()
                self._model = self._load()
                print(f"Modell geladen in {time.monotonic() - started:.1f} s", flush=True)
            started = time.monotonic()
            result = self._model.generate_image(
                seed=int.from_bytes(os.urandom(4), "big"),
                prompt=prompt,
                image_paths=[reference],
                num_inference_steps=STEPS,
                width=SIZE,
                height=SIZE,
            )
            output = io.BytesIO()
            result.image.save(output, format="PNG")
            print(f"Bild fertig in {time.monotonic() - started:.1f} s", flush=True)
            return output.getvalue()
        finally:
            self._last_used = time.monotonic()
            if IDLE_UNLOAD_SECONDS == 0 and self._model is not None:
                self._unload()

    def generate(self, prompt, reference):
        """PNG-Bytes, oder None wenn bereits ein Auftrag läuft."""
        if not self._slot.acquire(blocking=False):
            return None
        try:
            return self._worker.submit(self._run, prompt, reference).result()
        finally:
            self._slot.release()

    @property
    def loaded(self):
        return self._model is not None

    def _unload(self):
        self._model = None
        gc.collect()
        try:
            import mlx.core as mx
            mx.clear_cache()
        except Exception:  # noqa: BLE001 - Speicherfreigabe ist best effort
            pass
        print("Modell entladen", flush=True)

    def unload_when_idle(self):
        while True:
            time.sleep(30)
            if self._model is None or time.monotonic() - self._last_used < IDLE_UNLOAD_SECONDS:
                continue
            if not self._slot.acquire(blocking=False):
                continue
            try:
                self._worker.submit(self._unload).result()
            finally:
                self._slot.release()


HOLDER = ModelHolder()


def parse_request(raw):
    request = json.loads(raw)
    if not isinstance(request, dict):
        raise ValueError
    prompt, source = request.get("prompt"), request.get("image")
    if (request.get("model") != MODEL_NAME or request.get("n", 1) != 1 or not isinstance(prompt, str)
            or not 1 <= len(prompt.strip()) <= MAX_PROMPT or not isinstance(source, str)):
        raise ValueError
    media, separator, encoded = source.partition(",")
    if not separator or media not in {"data:image/jpeg;base64", "data:image/png;base64"}:
        raise ValueError
    decoded = base64.b64decode(encoded, validate=True)
    with Image.open(io.BytesIO(decoded), formats=["PNG", "JPEG"]) as uploaded:
        if uploaded.width * uploaded.height > Image.MAX_IMAGE_PIXELS:
            raise ValueError
        reference = uploaded.convert("RGB")
    # Vorlage nicht größer als das Ergebnis: Eine 1024er-Referenz vervierfacht die Bild-Tokens und kostete auf dem
    # 16-GB-Mac ~107 s statt ~30 s pro Bild.
    reference.thumbnail((SIZE, SIZE))
    return prompt.strip(), reference


class Handler(BaseHTTPRequestHandler):
    server_version = "GodaiLocal/1"
    sys_version = ""

    def setup(self):
        super().setup()
        self.connection.settimeout(20)

    def log_message(self, fmt, *args):  # nur Pfad und Status, nie Inhalte
        print(f"{self.command} {self.path.split('?')[0]} {args[1] if len(args) > 1 else ''}", flush=True)

    def send_json(self, status, value):
        body = json.dumps(value).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/health":
            self.send_json(200, {"status": "ready", "model": MODEL_NAME, "loaded": HOLDER.loaded})
        else:
            self.send_json(404, {"error": {"message": "Unknown route"}})

    def do_POST(self):
        if self.path != "/v1/images/generations":
            self.send_json(404, {"error": {"message": "Unknown route"}})
            return
        auth = self.headers.get("Authorization", "").encode()
        if not hmac.compare_digest(auth, f"Bearer {TOKEN}".encode()):
            self.send_json(401, {"error": {"message": "Unauthorized"}})
            return
        try:
            length = int(self.headers.get("Content-Length", "0"))
            if not 0 < length <= MAX_BODY:
                raise ValueError
            prompt, reference = parse_request(self.rfile.read(length))
        except (ValueError, binascii.Error, OSError, UnidentifiedImageError, Image.DecompressionBombError):
            self.send_json(400, {"error": {"message": "A valid prompt and reference image are required"}})
            return
        try:
            png = HOLDER.generate(prompt, reference)
        except Exception as error:  # noqa: BLE001 - Details bleiben lokal, nach außen nur 503
            print(f"Generierung fehlgeschlagen: {type(error).__name__}", flush=True)
            self.send_json(503, {"error": {"message": "Local image model unavailable"}})
            return
        if png is None:
            self.send_json(503, {"error": {"message": "Local image model busy"}})
            return
        self.send_json(200, {"created": int(time.time()),
                             "data": [{"b64_json": base64.b64encode(png).decode()}]})


if __name__ == "__main__":
    if not MODEL_DIR.is_dir():
        raise SystemExit(f"Modellordner fehlt: {MODEL_DIR}")
    threading.Thread(target=HOLDER.unload_when_idle, daemon=True).start()
    with ThreadingHTTPServer(("127.0.0.1", PORT), Handler) as server:
        print(f"Godai FLUX bereit auf 127.0.0.1:{PORT} ({SIZE} px, {STEPS} Schritte, Modell lädt bei Bedarf)",
              flush=True)
        server.serve_forever()
