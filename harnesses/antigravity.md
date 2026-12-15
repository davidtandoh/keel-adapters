# Antigravity Integration

- **Managed rule sync target:** `~/.gemini/GEMINI.md`
- **Skills installation:** `~/.gemini/antigravity/skills/` via `keel method sync` or `keel-pack/scripts/install.sh --harness antigravity --apply`
- **Read-only Keel MCP:** Register `keel mcp` over stdio with:

```sh
agy mcp add keel -- keel mcp --config ~/.config/keel/fleet.yaml
```

Antigravity native subagents and swarms should query `keel_governor_status` over MCP to verify machine readiness before spinning up isolated worktree workers, and can also call `keel_status`, `keel_doctor`, `keel_inspect`, `keel_advise`, `keel_decisions`, `keel_housekeep`, `keel_workers`, `keel_proposals`, `keel_sessions_list`, `keel_sessions_search`, and `keel_sessions_read` read-only.

In terminal workflows, Spec 22 plain-English aliases (`keel cleanup`, `keel inbox`, `keel skill-review`) map directly to `keel housekeep`, `keel front-door`, and `keel backpass`.
