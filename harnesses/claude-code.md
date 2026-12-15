# Claude Code Integration

- **Managed rule sync targets:** `~/.claude/CLAUDE.md` and `~/.claude/rules/` (via `keel method sync`)
- **Hook wiring:** Wire `destructive-command-guard.py` from `keel-pack` as a `PreToolUse` `Bash` matcher in `~/.claude/settings.json`
- **Read-only Keel MCP:** Register `keel mcp` over stdio with:

```sh
claude mcp add keel -- keel mcp --config ~/.config/keel/fleet.yaml
```

Before launching parallel subagents, check machine readiness with `keel_governor_status` over MCP (or run `keel governor status --json` and `keel accounts --json` in the shell). All 12 `keel mcp` tools (`keel_status`, `keel_doctor`, `keel_inspect`, `keel_governor_status`, `keel_advise`, `keel_decisions`, `keel_housekeep`, `keel_workers`, `keel_proposals`, `keel_sessions_list`, `keel_sessions_search`, `keel_sessions_read`) are strictly read-only.

For human terminal checks, `keel cleanup` (`keel housekeep`), `keel inbox` (`keel front-door`), and `keel skill-review` (`keel backpass`) work interchangeably.
