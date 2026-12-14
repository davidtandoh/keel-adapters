#!/usr/bin/env python3
"""Loopback OTLP/HTTP JSON redacting proxy and idle-poll noise filter.

Listens on loopback (default 127.0.0.1:4318), redacts common secret patterns
from span/resource string attributes, optionally drops noisy idle poll-only
spans (`--drop-span-name`, e.g. `poll` or `healthz` when error status != 2),
and forwards bounded payloads to a local HTTP or verified HTTPS OTLP collector.

Python 3 standard library only.
"""

from __future__ import annotations

import argparse
import http.client
import json
import re
import ssl
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from typing import Any
from urllib.parse import urlsplit

MAX_BODY_BYTES = 8 * 1024 * 1024
FORWARD_TIMEOUT_SECS = 5
REDACTION_MARKER = "[REDACTED]"
SECRET_RE = [
    re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----[\s\S]*?-----END [A-Z ]*PRIVATE KEY-----"),
    re.compile(r"(?i)\b(bearer|basic)\s+[A-Za-z0-9._~+/=-]{8,}"),
    re.compile(r"\b(?:sk-[A-Za-z0-9]{20,}|ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|AKIA[0-9A-Z]{16})\b"),
    re.compile(r"(?i)\b(api[_-]?key|password|secret|token|authorization)\s*[:=]\s*['\"]?[^\s'\";,]{6,}"),
]


def redact_text(value: str) -> str:
    out = value
    for pat in SECRET_RE:
        out = pat.sub(REDACTION_MARKER, out)
    return out


def redact_attributes(attrs: list[dict[str, Any]]) -> None:
    for attr in attrs:
        val = attr.get("value")
        if isinstance(val, dict) and isinstance(val.get("stringValue"), str):
            val["stringValue"] = redact_text(val["stringValue"])


def filter_and_redact_otlp_json(payload: dict[str, Any], drop_names: set[str]) -> tuple[dict[str, Any], int]:
    kept_resources: list[dict[str, Any]] = []
    dropped = 0
    for rs in payload.get("resourceSpans", []):
        if not isinstance(rs, dict):
            continue
        res = rs.get("resource")
        if isinstance(res, dict) and isinstance(res.get("attributes"), list):
            redact_attributes(res["attributes"])
        kept_scopes: list[dict[str, Any]] = []
        for ss in rs.get("scopeSpans", []):
            if not isinstance(ss, dict):
                continue
            kept_spans: list[dict[str, Any]] = []
            for span in ss.get("spans", []):
                if not isinstance(span, dict):
                    continue
                name = str(span.get("name", ""))
                status_code = span.get("status", {}).get("code") if isinstance(span.get("status"), dict) else None
                if name in drop_names and status_code != 2:
                    dropped += 1
                    continue
                if isinstance(span.get("attributes"), list):
                    redact_attributes(span["attributes"])
                for ev in span.get("events", []):
                    if isinstance(ev, dict) and isinstance(ev.get("attributes"), list):
                        redact_attributes(ev["attributes"])
                kept_spans.append(span)
            if kept_spans:
                ss_copy = dict(ss)
                ss_copy["spans"] = kept_spans
                kept_scopes.append(ss_copy)
        if kept_scopes:
            rs_copy = dict(rs)
            rs_copy["scopeSpans"] = kept_scopes
            kept_resources.append(rs_copy)
    out = dict(payload)
    out["resourceSpans"] = kept_resources
    return out, dropped


def validate_upstream(url: str) -> tuple[str, str, int, str]:
    parsed = urlsplit(url)
    if parsed.scheme not in {"http", "https"} or not parsed.hostname:
        raise ValueError("upstream must be an http:// (loopback) or https:// origin")
    if parsed.username or parsed.password or parsed.query or parsed.fragment:
        raise ValueError("upstream must not contain credentials, query, or fragment")
    if parsed.scheme == "http" and parsed.hostname not in {"127.0.0.1", "localhost", "::1"}:
        raise ValueError("plain http:// upstream is allowed only on loopback")
    port = parsed.port or (443 if parsed.scheme == "https" else 80)
    base_path = parsed.path.rstrip("/")
    return parsed.scheme, parsed.hostname, port, base_path


def make_handler(upstream: tuple[str, str, int, str], drop_names: set[str]):
    scheme, host, port, base_path = upstream
    ssl_ctx = ssl.create_default_context() if scheme == "https" else None

    class Handler(BaseHTTPRequestHandler):
        def log_message(self, fmt: str, *args: Any) -> None:
            # Never log request payloads or tokens.
            sys.stderr.write(f"otlp-filter: {fmt % args}\n")

        def do_GET(self) -> None:
            if self.path == "/health":
                body = b'{"status":"ok"}\n'
                self.send_response(200)
                self.send_header("Content-Type", "application/json")
                self.send_header("Content-Length", str(len(body)))
                self.end_headers()
                self.wfile.write(body)
                return
            self.send_error(404)

        def do_POST(self) -> None:
            if self.path != "/v1/traces":
                self.send_error(404)
                return
            try:
                length = int(self.headers.get("Content-Length", "0"))
            except ValueError:
                self.send_error(400)
                return
            if length <= 0 or length > MAX_BODY_BYTES:
                self.send_error(413 if length > MAX_BODY_BYTES else 400)
                return
            ctype = (self.headers.get("Content-Type") or "").split(";")[0].strip().lower()
            if ctype != "application/json":
                self.send_error(415, "Only application/json OTLP payloads are supported")
                return
            raw = self.rfile.read(length)
            try:
                parsed = json.loads(raw.decode("utf-8"))
            except (UnicodeDecodeError, json.JSONDecodeError):
                self.send_error(400)
                return
            if not isinstance(parsed, dict):
                self.send_error(400)
                return

            filtered, _ = filter_and_redact_otlp_json(parsed, drop_names)
            if not filtered.get("resourceSpans"):
                ack = b"{}"
                self.send_response(200)
                self.send_header("Content-Type", "application/json")
                self.send_header("Content-Length", str(len(ack)))
                self.end_headers()
                self.wfile.write(ack)
                return

            outgoing = json.dumps(filtered, separators=(",", ":")).encode("utf-8")
            conn = (
                http.client.HTTPSConnection(host, port, timeout=FORWARD_TIMEOUT_SECS, context=ssl_ctx)
                if scheme == "https"
                else http.client.HTTPConnection(host, port, timeout=FORWARD_TIMEOUT_SECS)
            )
            try:
                conn.request(
                    "POST",
                    f"{base_path}/v1/traces",
                    body=outgoing,
                    headers={"Content-Type": "application/json"},
                )
                resp = conn.getresponse()
                resp_body = resp.read(64 * 1024)
                self.send_response(resp.status)
                self.send_header("Content-Type", "application/json")
                self.send_header("Content-Length", str(len(resp_body)))
                self.end_headers()
                self.wfile.write(resp_body)
            except OSError:
                self.send_error(502, "Upstream collector unreachable")
            finally:
                conn.close()

    return Handler


def main() -> int:
    parser = argparse.ArgumentParser(description="Loopback OTLP JSON redacting noise filter.")
    parser.add_argument("--listen", default="127.0.0.1:4318", help="Loopback bind address host:port.")
    parser.add_argument("--upstream", required=True, help="Target collector base URL (https:// or loopback http://).")
    parser.add_argument("--drop-span-name", action="append", default=["poll", "healthz"], help="Non-error span names to suppress.")
    args = parser.parse_args()

    host, _, port_str = args.listen.rpartition(":")
    if host not in {"127.0.0.1", "localhost", "::1"}:
        raise SystemExit("Refusing to bind OTLP filter outside loopback")
    upstream = validate_upstream(args.upstream)
    server = ThreadingHTTPServer((host, int(port_str)), make_handler(upstream, set(args.drop_span_name)))
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
