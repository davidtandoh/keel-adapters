# Superlogical Rex (`session_backend.default: rex`)

Use **Superlogical Rex** (`1.0+`, macOS >= 15 or Linux server) as your `session_backend` when you want persistent managed sessions with optional mobile access over Rex's own embedded Tailscale node.

## 1. Prerequisites

- Superlogical Rex `1.0+` on macOS >= 15 or Linux server
- Local Rex daemon listening on loopback (`http://127.0.0.1:7440` by default)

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

Validate locally:

```sh
keel adapter check --config session-backend/rex.yaml --json
```

## 3. Single-Controller Invariant (Watch vs. Takeover)

Configuring `session_backend.default: rex` preserves Keel's strict single-controller invariant:

1. **Read-only watch by default:** Viewing sessions in Keel Studio **Watch** or via `rex` never acquires a write lock or injects terminal input.
2. **Explicit human takeover:** Pressing **Take over** acquires an exclusive controller lease (`Human takeover`) before any input can be sent.
3. **Automatic handback:** Pressing **Hand back** or exceeding `idle_detach_secs` (default `900s`) returns exclusive control to the coding agent (`Agent`).

## 4. Mobile Access via Embedded Tailscale Node (`rex server tailscale pair`)

Rex includes an embedded Tailscale node so you can pair a mobile client without altering your existing host Tailscale setup or tailnet configuration:

```sh
rex server tailscale pair
```

Keel continues talking to the Rex daemon over loopback (`rex_url: http://127.0.0.1:7440`) while mobile clients reach Rex through the paired embedded Tailscale identity.
