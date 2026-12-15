# Superlogical Rex (`session_backend.default: rex`)

Use **Superlogical Rex** (`1.0.1+`, Linux server or macOS; `rex-app` requires `macOS >= 15`) as your `session_backend` when you want persistent managed sessions with optional mobile access over Rex's embedded Tailscale node.

## 1. Prerequisites & Loopback Listener Setup

- Superlogical Rex `1.0.1+` (`rex-app` requires `macOS >= 15` on macOS)
- Stock Rex `1.0.1` listens on a local Unix socket (`rex server status` shows `unix://...`) by default, while Keel `0.1.1` probes the loopback HTTP/WebSocket endpoint configured in `rex_url` (e.g., `http://127.0.0.1:7440`). Until Rex exposes that HTTP listener, `keel workers backends --config session-backend/rex.yaml --json` reports `"detected": {"rex": false}` and falls back to `"resolved": {"configured": "rex", "kind": "none"}`.

Expose Rex to Keel over loopback:

```sh
rex server run --extra-listen http://127.0.0.1:7440 --allow-anonymous
```

> **Security note:** `--allow-anonymous` grants full local access to plain TCP callers. Bind `--extra-listen` strictly to `127.0.0.1` — never expose `--allow-anonymous` to LAN or tailnet interfaces.

## 2. Manifest Recipe (`session-backend/rex.yaml`)

```yaml
schema_version: "2"
rung: 1
hosts:
  local:
    profile: laptop
    connection: {kind: local}
    capabilities: [core, hygiene]
session_backend:
  default: rex
  rex_url: http://127.0.0.1:7440
  idle_detach_secs: 900
```

Validate the manifest and verify Rex detection:

```sh
keel adapter check --config session-backend/rex.yaml --json
keel workers backends --config session-backend/rex.yaml --json
```

When the loopback listener is running, `keel workers backends` reports `"detected": {"rex": true}` and `"resolved": { "configured": "rex", "kind": "rex" }`.

## 3. Single-Controller Invariant (Watch vs. Takeover)

Configuring `session_backend.default: rex` preserves Keel's strict single-controller invariant:

1. **Read-only watch by default:** Studio Watch opens read-only (`write_enabled: false`) and never acquires a write lock or injects terminal input.
2. **Explicit CLI takeover:** Pressing **Take over** acquires an exclusive lease (`terminal_transport: "cli_only"`) for your CLI until **Hand back** releases it cleanly.
3. **Metadata-only timeout setting:** `idle_detach_secs` (default `900s`) is recorded in config and lease metadata rather than auto-enforced by a background reaper on browser PTYs — press **Hand back** explicitly when finished.

## 4. Mobile Access via Embedded Tailscale Node

Rex includes an embedded Tailscale node so you can pair a mobile client without altering your host tailnet configuration (`rex-app` requires `macOS >= 15` on macOS). Run the Tailscale setup commands in order:

```sh
rex server tailscale login
rex server tailscale on
rex server tailscale pair
```

Keel continues talking to Rex over loopback (`rex_url: http://127.0.0.1:7440`) while mobile clients connect through the paired embedded Tailscale identity.
