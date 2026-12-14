# `session-backend/` — Watch, Lease Takeover & Multiplexers

Keel enforces a strict **single-controller invariant** across all session backends:

1. **Watch starts read-only:** Observing terminal output or Studio **Watch** never acquires a write lock or sends input.
2. **Input requires an explicit takeover lease:** Pressing **Take over** acquires an exclusive controller lease with an operator badge (`Human takeover`).
3. **Clean handback:** Pressing **Hand back** (or expiring after `idle_detach_secs`, default `900s`) returns control to the coding agent (`Agent`).

## Backends

| Backend | File | Best For |
| --- | --- | --- |
| `tmux` *(portable default)* | [`tmux.yaml`](tmux.yaml) | Standard macOS/Linux hosts with zero daemon setup |
| `herdr` | [`herdr.yaml`](herdr.yaml) | Hosts running Herdr panes (`herdr_bin: herdr`) |
| `rex` | [`rex.yaml`](rex.yaml) | Local loopback Rex daemon (`http://127.0.0.1:7440`) |
| `none` | [`none.yaml`](none.yaml) | Strict read-only fleet diagnostics (human takeover disabled) |
