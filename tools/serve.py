#!/usr/bin/env python3
"""Serve the DigiHoard web build and proxy photo recognition to Grok."""

from __future__ import annotations

import base64
import json
import os
import sys
import urllib.error
import urllib.request
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
WEB_ROOT = ROOT / "build" / "web"
API_URL = "https://api.grok.com/v1/responses"
DEFAULT_MODEL = "grok-4.7"
MAX_BODY_BYTES = 20 * 1024 * 1024

ITEM_SCHEMA = {
    "type": "object",
    "additionalProperties": False,
    "required": ["items"],
    "properties": {
        "items": {
            "type": "array",
            "items": {
                "type": "object",
                "additionalProperties": False,
                "required": ["name", "x", "y", "width", "height", "confidence"],
                "properties": {
                    "name": {"type": "string"},
                    "x": {"type": "number"},
                    "y": {"type": "number"},
                    "width": {"type": "number"},
                    "height": {"type": "number"},
                    "confidence": {"type": "number"},
                },
            },
        }
    },
}

PROMPT = """You are cataloging a storage inventory photo.
Identify every distinct physical object a person might later search for.
Ignore the table, floor, bag fabric, shadows, and empty background.
Use short specific names, including brand or type when visible.
Return normalized coordinates from 0 to 1 with origin at the top-left of the image.
x and y are the top-left of the object box. width and height are fractions of image size.
confidence is from 0 to 1.
If the photo has no catalogable objects, return an empty items array."""


def load_env() -> None:
    for name in (".env.local", ".env"):
        path = ROOT / name
        if not path.is_file():
            continue
        for raw in path.read_text().splitlines():
            line = raw.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            key, value = line.split("=", 1)
            key = key.strip()
            value = value.strip().strip("'").strip('"')
            os.environ.setdefault(key, value)


def api_key() -> str:
    return os.environ.get("XAI_API_KEY", "").strip()


def model_name() -> str:
    return os.environ.get("GROK_MODEL", DEFAULT_MODEL).strip() or DEFAULT_MODEL


def detect_mime(image_bytes: bytes) -> str:
    if image_bytes.startswith(b"\x89PNG\r\n\x1a\n"):
        return "image/png"
    if image_bytes.startswith(b"\xff\xd8"):
        return "image/jpeg"
    if image_bytes.startswith(b"RIFF") and image_bytes[8:12] == b"WEBP":
        return "image/webp"
    if image_bytes.startswith(b"\x00\x00\x01\x00"):
        return "image/x-icon"
    return "image/jpeg"


def extract_output_text(payload: dict) -> str:
    if isinstance(payload.get("output_text"), str) and payload["output_text"].strip():
        return payload["output_text"]

    chunks: list[str] = []
    for item in payload.get("output") or []:
        if not isinstance(item, dict):
            continue
        if item.get("type") not in (None, "message"):
            continue
        for part in item.get("content") or []:
            if isinstance(part, dict) and isinstance(part.get("text"), str):
                chunks.append(part["text"])
    if chunks:
        return "\n".join(chunks)

    choices = payload.get("choices") or []
    if choices and isinstance(choices[0], dict):
        message = choices[0].get("message") or {}
        content = message.get("content")
        if isinstance(content, str):
            return content
    raise ValueError("Grok returned no text output.")


def parse_items(text: str) -> list[dict]:
    cleaned = text.strip()
    if cleaned.startswith("```"):
        cleaned = cleaned.strip("`")
        if cleaned.startswith("json"):
            cleaned = cleaned[4:]
        cleaned = cleaned.strip()
    data = json.loads(cleaned)
    items = data["items"] if isinstance(data, dict) else data
    if not isinstance(items, list):
        raise ValueError("Grok JSON did not include an items array.")

    parsed = []
    for item in items:
        if not isinstance(item, dict):
            continue
        name = str(item.get("name") or "").strip()
        if not name:
            continue
        parsed.append(
            {
                "name": name,
                "x": float(item.get("x", 0)),
                "y": float(item.get("y", 0)),
                "width": float(item.get("width", 0.1)),
                "height": float(item.get("height", 0.1)),
                "confidence": float(item.get("confidence", 0.8)),
            }
        )
    return parsed


def available_language_models() -> list[str]:
    key = api_key()
    if not key:
        return []
    request = urllib.request.Request(
        "https://api.grok.com/v1/language-models",
        headers={"Authorization": f"Bearer {key}"},
    )
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            payload = json.loads(response.read().decode("utf-8"))
    except Exception:
        return []
    names = []
    for model in payload.get("models") or []:
        if isinstance(model, dict) and model.get("id"):
            names.append(str(model["id"]))
    return names


def model_access_error(original: str) -> str:
    models = available_language_models()
    if models:
        return (
            f"{original} This key can use: {', '.join(models)}. "
            "Set GROK_MODEL in .env.local to one of those names."
        )
    return (
        f"{original} This API key has no image-understanding models. "
        "In the Grok console, edit the key and allow a vision model such as grok-4.7. "
        "Image-generation models like grok-imagine-image cannot catalog a photo."
    )


def recognize(image_data: str) -> list[dict]:
    key = api_key()
    if not key:
        raise RuntimeError(
            "XAI_API_KEY is missing. Copy .env.example to .env.local and add your key."
        )

    try:
        image_bytes = base64.b64decode(image_data, validate=True)
    except Exception as exc:
        raise ValueError("imageData must be base64-encoded image bytes.") from exc

    if len(image_bytes) < 32:
        raise ValueError("Uploaded image is too small to analyze.")

    mime = detect_mime(image_bytes)
    data_url = f"data:{mime};base64,{image_data}"
    body = {
        "model": model_name(),
        "store": False,
        "reasoning": {"effort": "low"},
        "input": [
            {
                "role": "user",
                "content": [
                    {
                        "type": "input_image",
                        "image_url": data_url,
                        "detail": "high",
                    },
                    {"type": "input_text", "text": PROMPT},
                ],
            }
        ],
        "text": {
            "format": {
                "type": "json_schema",
                "name": "inventory_items",
                "schema": ITEM_SCHEMA,
            }
        },
    }

    request = urllib.request.Request(
        API_URL,
        data=json.dumps(body).encode("utf-8"),
        headers={
            "Authorization": f"Bearer {key}",
            "Content-Type": "application/json",
        },
        method="POST",
    )

    try:
        with urllib.request.urlopen(request, timeout=240) as response:
            payload = json.loads(response.read().decode("utf-8"))
    except urllib.error.HTTPError as exc:
        detail = exc.read().decode("utf-8", errors="replace")
        try:
            parsed = json.loads(detail)
            message = (
                parsed.get("error", {}).get("message")
                if isinstance(parsed.get("error"), dict)
                else parsed.get("error")
            )
        except json.JSONDecodeError:
            message = None
        text = message or f"Grok API error ({exc.code})."
        if exc.code == 404 or "does not have access" in text or "does not exist" in text:
            text = model_access_error(text)
        raise RuntimeError(text) from exc
    except TimeoutError as exc:
        raise RuntimeError("Grok took too long to analyze this photo. Try again.") from exc
    except urllib.error.URLError as exc:
        raise RuntimeError(f"Could not reach the Grok API: {exc.reason}") from exc

    if payload.get("error"):
        error = payload["error"]
        if isinstance(error, dict):
            raise RuntimeError(error.get("message") or "Grok API returned an error.")
        raise RuntimeError(str(error))

    return parse_items(extract_output_text(payload))


class DigiHoardHandler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(WEB_ROOT), **kwargs)

    def log_message(self, format: str, *args) -> None:
        sys.stderr.write("%s - %s\n" % (self.address_string(), format % args))

    def _send_json(self, status: int, payload: dict) -> None:
        body = json.dumps(payload).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self) -> None:
        if self.path.split("?", 1)[0] == "/api/health":
            load_env()
            self._send_json(
                200,
                {
                    "ok": True,
                    "hasKey": bool(api_key()),
                    "model": model_name(),
                    "languageModels": available_language_models(),
                },
            )
            return
        super().do_GET()

    def do_POST(self) -> None:
        if self.path.split("?", 1)[0] != "/api/recognize":
            self._send_json(404, {"error": "Not found"})
            return

        length = int(self.headers.get("Content-Length") or "0")
        if length <= 0 or length > MAX_BODY_BYTES:
            self._send_json(400, {"error": "Request body is missing or too large."})
            return

        try:
            load_env()
            payload = json.loads(self.rfile.read(length).decode("utf-8"))
            image_data = payload.get("imageData")
            if not isinstance(image_data, str) or not image_data:
                raise ValueError("imageData is required.")
            items = recognize(image_data)
            self._send_json(200, {"items": items, "model": model_name()})
        except ValueError as exc:
            self._send_json(400, {"error": str(exc)})
        except RuntimeError as exc:
            self._send_json(503, {"error": str(exc)})
        except Exception as exc:
            sys.stderr.write(f"recognize error: {type(exc).__name__}: {exc}\n")
            self._send_json(500, {"error": f"Recognition failed: {exc}"})


def main() -> None:
    load_env()
    if not WEB_ROOT.is_dir():
        raise SystemExit("Build the web app first: flutter build web")

    host = "127.0.0.1"
    port = int(os.environ.get("PORT", "8765"))
    server = ThreadingHTTPServer((host, port), DigiHoardHandler)
    key_state = "configured" if api_key() else "missing"
    print(f"DigiHoard running at http://{host}:{port}/")
    print(f"Grok model: {model_name()}")
    print(f"XAI_API_KEY: {key_state}")
    server.serve_forever()


if __name__ == "__main__":
    main()
