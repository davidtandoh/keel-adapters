# Codex CLI Integration

- **Managed rule sync target:** `~/.codex/AGENTS.md` (via `keel method sync`)
- **Transcript & token accounting:** Scans local Codex session JSONL files read-only (redacting secret values)
- **Read-only Keel MCP:** Register `keel mcp` cleanly with:

```sh
keel mcp register --config fleet.yaml --harness codex --apply
```

## Optional OTLP Tracing (Strict Loopback Export Cap)

Point Codex OTLP export at `tracing/otlp_redacting_filter.py` (`127.0.0.1:4318`) with a `<= 2000ms` timeout so local tracing never blocks or leaks credentials when an upstream collector is offline.
