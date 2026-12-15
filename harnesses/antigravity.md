# Antigravity Integration

- **Skills installation:** Installed via `keel-pack/scripts/install.sh --harness antigravity --apply` to `~/.gemini/config/skills/` (or `~/.gemini/antigravity/skills/` on older standalone IDE builds).
- **Rule projection scope:** `keel method sync` projects `AGENTS.md` / `CLAUDE.md` instructions for `claude` and `codex` only (`--harness claude | codex | all`); it does not support Antigravity or install skills.
- **Read-only Keel MCP:** Register `keel mcp` over stdio with:

```sh
agy mcp add keel -- keel mcp --config ~/.config/keel/fleet.yaml
```

> Omit `--config ~/.config/keel/fleet.yaml` if you have not created a `fleet.yaml` manifest yet.

Antigravity native subagents and swarms should query `keel_governor_status` over MCP to verify machine readiness (`Green` / `Yellow` / `Red` pressure & headroom) before spinning up isolated worktree workers. The 12 strictly read-only `keel mcp` tools break down into three groups:

1. **Host readiness & hygiene:** `keel_status`, `keel_doctor`, `keel_inspect`, `keel_governor_status`
2. **Fleet, cleanup & proposals:** `keel_workers`, `keel_decisions`, `keel_housekeep`, `keel_proposals`, `keel_advise`
3. **Redacted session diagnostics:** `keel_sessions_list`, `keel_sessions_search`, `keel_sessions_read`

In terminal workflows, Spec 22 plain-English aliases (`keel cleanup`, `keel inbox`, `keel skill-review`) map directly to `keel housekeep`, `keel front-door`, and `keel backpass`.
