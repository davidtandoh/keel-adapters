# Antigravity Integration

- **Managed rule sync target:** `~/.gemini/GEMINI.md`
- **Skills installation:** `~/.gemini/antigravity/skills/` via `keel method sync` or `keel-pack/scripts/install.sh --harness antigravity --apply`
- **Read-only Keel MCP:** Register via:

```sh
keel mcp register --config fleet.yaml --harness antigravity --apply
```

Antigravity native subagents and swarms can query `keel_router_check` read-only over MCP before spinning up isolated worktree workers.
