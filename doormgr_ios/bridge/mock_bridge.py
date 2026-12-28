#!/usr/bin/env python3
"""DoorMgr Bridge mock — a zero-dependency demo backend for Doors (iOS).

This server is ONLY a software demo. It does not energise a relay or a real
magnetic lock. It exposes the same small HTTP contract the iOS app uses:

    GET  /api/health
    GET  /api/doors
    GET  /api/doors/<id>
    POST /api/doors/<id>/unlock    {"source": "ios"}

Run:
    python mock_bridge.py --host 0.0.0.0 --port 8787

The default demo bearer token is demo-token-change-me. Change it with
--token. Use only on a trusted LAN; do not expose this demo to the internet.
"""

from __future__ import annotations

import argparse
import json
import secrets
import socket
import sys
import threading
import time
import urllib.parse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from typing import Any, Dict, Optional


class DoorError(Exception):
    def __init__(self, status: int, message: str, retry_after_ms: Optional[int] = None):
        super().__init__(message)
        self.status = status
        self.message = message
        self.retry_after_ms = retry_after_ms


class MockDoors:
    def __init__(self, relock_ms: int, rate_limit_ms: int):
        self.relock_ms = max(200, relock_ms)
        self.rate_limit_ms = max(0, rate_limit_ms)
        self._lock = threading.RLock()
        self._doors: Dict[str, Dict[str, Any]] = {
            "door-1": self._make_door("door-1", "1号门禁"),
            "door-2": self._make_door("door-2", "2号门禁"),
            "door-3": self._make_door("door-3", "实验室门"),
        }

    @staticmethod
    def _make_door(door_id: str, name: str) -> Dict[str, Any]:
        return {
            "id": door_id,
            "name": name,
            "online": True,
            "locked": True,
            "relock_at": 0.0,
            "last_unlock": 0.0,
        }

    @staticmethod
    def _remaining_ms(door: Dict[str, Any], now: float) -> int:
        if door["locked"] or door["relock_at"] <= 0:
            return 0
        return max(0, int((door["relock_at"] - now) * 1000))

    def _tick(self, door: Dict[str, Any], now: float) -> None:
        # The mock automatically restores the "magnet" when the timer ends.
        # A real controller/relay must provide the same fail-safe timing.
        if not door["locked"] and door["relock_at"] > 0 and now >= door["relock_at"]:
            door["locked"] = True
            door["relock_at"] = 0.0

    def public(self, door: Dict[str, Any], now: Optional[float] = None) -> Dict[str, Any]:
        now = time.time() if now is None else now
        self._tick(door, now)
        return {
            "id": door["id"],
            "name": door["name"],
            "online": bool(door["online"]),
            "locked": bool(door["locked"]),
            "state": "locked" if door["locked"] else "unlocked",
            "relock_in_ms": self._remaining_ms(door, now),
        }

    def _get(self, door_id: str) -> Dict[str, Any]:
        door = self._doors.get(door_id)
        if door is None:
            raise DoorError(404, "门禁不存在")
        return door

    def list_doors(self) -> list[Dict[str, Any]]:
        with self._lock:
            now = time.time()
            return [self.public(door, now) for door in self._doors.values()]

    def get_door(self, door_id: str) -> Dict[str, Any]:
        with self._lock:
            now = time.time()
            return self.public(self._get(door_id), now)

    def unlock(self, door_id: str) -> Dict[str, Any]:
        with self._lock:
            now = time.time()
            door = self._get(door_id)
            self._tick(door, now)

            if not door["online"]:
                raise DoorError(503, "门禁离线")

            if self.rate_limit_ms > 0 and now - door["last_unlock"] < self.rate_limit_ms / 1000.0:
                retry = max(1, int(self.rate_limit_ms - (now - door["last_unlock"]) * 1000))
                raise DoorError(429, "操作太频繁，请稍后再试", retry_after_ms=retry)

            door["last_unlock"] = now
            door["locked"] = False
            door["relock_at"] = now + self.relock_ms / 1000.0
            return self.public(door, now)


SERVICE: MockDoors
TOKEN: str


class Handler(BaseHTTPRequestHandler):
    server_version = "DoorMgrMock/2.0"
    protocol_version = "HTTP/1.1"

    # ----- helpers -----------------------------------------------------

    def _send_json(self, status: int, payload: Dict[str, Any]) -> None:
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        try:
            self.wfile.write(body)
        except (BrokenPipeError, ConnectionResetError):
            pass

    def _require_auth(self) -> bool:
        supplied = self.headers.get("Authorization", "")
        expected = "Bearer " + TOKEN
        if not secrets.compare_digest(supplied, expected):
            self._send_json(401, {"ok": False, "error": "未授权：缺少或错误的 Bearer 令牌"})
            return False
        return True

    def _read_json(self) -> Dict[str, Any]:
        try:
            length = int(self.headers.get("Content-Length") or "0")
        except ValueError:
            length = 0
        if length <= 0:
            return {}
        if length > 65536:
            raise DoorError(413, "请求体过大")
        raw = self.rfile.read(length)
        if not raw:
            return {}
        try:
            value = json.loads(raw.decode("utf-8"))
        except (UnicodeDecodeError, json.JSONDecodeError):
            raise DoorError(400, "请求体不是有效的 JSON")
        if not isinstance(value, dict):
            raise DoorError(400, "请求体必须是 JSON 对象")
        return value

    def _api_path(self, value: str) -> str:
        return urllib.parse.unquote(value).strip("/")

    def _common_headers(self) -> None:
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Referrer-Policy", "no-referrer")

    # ----- routes ------------------------------------------------------

    def do_GET(self) -> None:
        parsed = urllib.parse.urlsplit(self.path)
        path = parsed.path.rstrip("/") or "/"

        if path == "/api/health":
            self._send_json(
                200,
                {
                    "ok": True,
                    "mode": "mock",
                    "service": "DoorMgr Bridge mock",
                    "doors": len(SERVICE.list_doors()),
                },
            )
            return

        if not path.startswith("/api/"):
            self._send_json(404, {"ok": False, "error": "接口不存在"})
            return

        if not self._require_auth():
            return

        try:
            if path == "/api/doors":
                self._send_json(
                    200,
                    {"ok": True, "doors": SERVICE.list_doors(), "mode": "mock"},
                )
                return

            if path.startswith("/api/doors/"):
                rest = path[len("/api/doors/"):]
                door_id = self._api_path(rest)
                if rest and "/" not in rest and door_id:
                    self._send_json(200, {"ok": True, "door": SERVICE.get_door(door_id)})
                    return

            self._send_json(404, {"ok": False, "error": "接口不存在"})
        except DoorError as exc:
            self._send_json(exc.status, {"ok": False, "error": exc.message})

    def do_POST(self) -> None:
        parsed = urllib.parse.urlsplit(self.path)
        path = parsed.path.rstrip("/")

        if not path.startswith("/api/"):
            self._send_json(404, {"ok": False, "error": "接口不存在"})
            return
        if not self._require_auth():
            return

        try:
            body = self._read_json()
            source = str(body.get("source") or "api")[:40]
            parts = [self._api_path(part) for part in path.strip("/").split("/")]
            if len(parts) == 4 and parts[:2] == ["api", "doors"] and parts[3] == "unlock":
                door = SERVICE.unlock(parts[2])
                self._send_json(200, {"ok": True, "action": "unlock", "door": door})
                return
            self._send_json(404, {"ok": False, "error": "接口不存在"})
        except DoorError as exc:
            payload: Dict[str, Any] = {"ok": False, "error": exc.message}
            if exc.status == 429 and exc.retry_after_ms is not None:
                payload["retry_after_ms"] = exc.retry_after_ms
            self._send_json(exc.status, payload)

    def do_OPTIONS(self) -> None:
        self.send_response(204)
        self.send_header("Content-Length", "0")
        self.end_headers()

    def log_message(self, fmt: str, *args: Any) -> None:
        # Keep stdout useful but never print Authorization headers or tokens.
        sys.stdout.write("[%s] %s\n" % (time.strftime("%H:%M:%S"), fmt % args))
        sys.stdout.flush()


def local_ip() -> str:
    try:
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sock:
            sock.connect(("8.8.8.8", 80))
            return sock.getsockname()[0]
    except OSError:
        return "127.0.0.1"


def main() -> None:
    global SERVICE, TOKEN

    parser = argparse.ArgumentParser(description="DoorMgr Bridge mock (software demo only)")
    parser.add_argument("--host", default="0.0.0.0", help="bind address (default: 0.0.0.0)")
    parser.add_argument("--port", type=int, default=8787, help="TCP port (default: 8787)")
    parser.add_argument("--token", default="demo-token-change-me", help="bearer token")
    parser.add_argument("--relock-ms", type=int, default=5000, help="auto relock delay in milliseconds")
    parser.add_argument("--rate-limit-ms", type=int, default=1000, help="minimum gap between unlocks")
    args = parser.parse_args()

    TOKEN = args.token
    SERVICE = MockDoors(relock_ms=args.relock_ms, rate_limit_ms=args.rate_limit_ms)

    httpd = ThreadingHTTPServer((args.host, args.port), Handler)
    print("DoorMgr Bridge mock 正在运行（仅模拟，不控制真实门锁）")
    print(f"  本机健康检查 : http://127.0.0.1:{args.port}/api/health")
    print(f"  手机填写地址 : http://{local_ip()}:{args.port}")
    print(f"  Bearer 令牌  : {TOKEN}")
    print("  演示门禁 ID  : door-1（1号门禁）, door-2（2号门禁）, door-3（实验室门）")
    print(f"  自动复锁延时 : {args.relock_ms} ms")
    print("按 Ctrl+C 停止。")
    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        print("\n已停止。")
    finally:
        httpd.server_close()


if __name__ == "__main__":
    main()
