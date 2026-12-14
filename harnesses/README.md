# `harnesses/` — Coding Agent Harness Guides

Keel supports **Codex CLI**, **Claude Code**, and **Antigravity** out of the box (plus custom harnesses under `harnesses:` in `fleet.yaml`).

## Common Setup

```sh
# Preview read-only MCP registration across detected harnesses:
keel mcp register --config fleet.yaml --harness all

# Apply read-only MCP registration:
keel mcp register --config fleet.yaml --harness all --apply
```

See the individual guides:
- [`codex.md`](codex.md)
- [`claude-code.md`](claude-code.md)
- [`antigravity.md`](antigravity.md)
