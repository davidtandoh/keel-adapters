# Codex CLI Integration

- **Managed rule sync target:** `~/.codex/AGENTS.md` (via `keel method sync`)
- **Transcript & token accounting:** Scans local Codex session JSONL files read-only (redacting secret values)
- **Read-only Keel MCP:** Register `keel mcp` over stdio with:

```sh
codex mcp add keel -- keel mcp --config ~/.config/keel/fleet.yaml
```

Before dispatching parallel work, query `keel_governor_status` over MCP to verify machine readiness (`Green / Yellow / Red`), alongside the other 11 read-only MCP diagnostics (`keel_status`, `keel_doctor`, `keel_inspect`, `keel_advise`, `keel_decisions`, `keel_housekeep`, `keel_workers`, `keel_proposals`, `keel_sessions_list`, `keel_sessions_search`, `keel_sessions_read`).

For interactive terminal hygiene and review, you can use Spec 22 plain-English aliases: `keel cleanup` (`keel housekeep`), `keel inbox` (`keel front-door`), and `keel skill-review` (`keel backpass`).

## Optional OTLP Tracing (Strict Loopback Export Cap)

Point Codex OTLP export at `tracing/otlp_redacting_filter.py` (`127.0.0.1:4318`) with a `<= 2000ms` timeout so local tracing never blocks or leaks credentials when an upstream collector is offline.
