# `session-backend/` — Watch, Lease Takeover & Multiplexers

Keel enforces a strict **single-controller invariant** across all session backends:

1. **Watch starts read-only:** Studio Watch opens read-only (`write_enabled: false`) and never acquires a write lock or sends input.
2. **Input requires an explicit takeover lease:** Pressing **Take over** acquires an exclusive controller lease (`terminal_transport: "cli_only"` for CLI/Rex takeover) with an operator badge (`Human takeover`).
3. **Explicit handback:** Pressing **Hand back** releases the exclusive lease cleanly and returns control to the coding agent (`Agent`). `idle_detach_secs` (default `900s`) is recorded in config/metadata rather than auto-enforced by a background reaper on browser PTYs.

## Backends

| Backend | File | Guide | Best For |
| --- | --- | --- | --- |
| `tmux` *(portable default)* | [`tmux.yaml`](tmux.yaml) | — | Standard macOS/Linux hosts with zero daemon setup |
| `herdr` | [`herdr.yaml`](herdr.yaml) | [`../glass/herdr.md`](../glass/herdr.md) | Hosts running Herdr panes (`herdr_bin: herdr`) |
| `rex` | [`rex.yaml`](rex.yaml) | [`rex.md`](rex.md) | Superlogical Rex (`1.0.1+`, requires loopback `--extra-listen http://127.0.0.1:7440 --allow-anonymous` + mobile Tailscale pairing) |
| `none` | [`none.yaml`](none.yaml) | — | Strict read-only fleet diagnostics (human takeover disabled) |
