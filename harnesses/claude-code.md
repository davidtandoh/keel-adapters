# Claude Code Integration

- **Managed rule sync targets:** `~/.claude/CLAUDE.md` and `~/.claude/rules/`
- **Hook wiring:** Wire `destructive-command-guard.py` from `keel-pack` as a `PreToolUse` `Bash` matcher in `~/.claude/settings.json`
- **Read-only Keel MCP:** Register via:

```sh
keel mcp register --config fleet.yaml --harness claude --apply
```

Run `keel quota --json` or `keel governor status --json` to verify quota and host headroom visibility before launching parallel subagents.
