# `harnesses/` — Coding Agent Harness Guides

Keel supports **Codex CLI**, **Claude Code**, and **Antigravity** (plus custom harnesses under `harnesses:` in `fleet.yaml`):

- **Rule projection (`keel method sync`):** Projects `AGENTS.md` / `CLAUDE.md` rule instructions for `claude` and `codex` only (`--harness claude | codex | all`); it does not support Antigravity or install skills.
- **Skill installation (`keel-pack`):** Antigravity receives `keel-pack` skills via `keel-pack/scripts/install.sh --harness antigravity --apply`, which installs to `~/.gemini/config/skills/` (`~/.gemini/antigravity/skills/` on older standalone IDE builds).

## Read-Only Keel MCP Registration (Per-Harness Stdio)

Register `keel mcp` as a read-only stdio MCP server using each harness's native CLI:

```sh
# Claude Code
claude mcp add keel -- keel mcp --config ~/.config/keel/fleet.yaml

# Codex CLI
codex mcp add keel -- keel mcp --config ~/.config/keel/fleet.yaml

# Antigravity
agy mcp add keel -- keel mcp --config ~/.config/keel/fleet.yaml
```

> Omit `--config ~/.config/keel/fleet.yaml` if you have not created a `fleet.yaml` manifest yet.

### Available Read-Only MCP Tools (12 Tools)

`keel mcp` exposes 12 strictly read-only diagnostic tools (zero write, shell, or dispatch mutation permissions), organized into three groups:

#### 1. Host readiness & hygiene

| Tool | Purpose |
| --- | --- |
| `keel_status` | Hardware, host connectivity, and tool inventory across the fleet |
| `keel_doctor` | Prerequisites, resource pressure, and config validity checks |
| `keel_inspect` | Local and SSH host hygiene findings |
| `keel_governor_status` | Machine readiness before dispatch (`Green` / `Yellow` / `Red` pressure & headroom) |

#### 2. Fleet, cleanup & proposals

| Tool | Purpose |
| --- | --- |
| `keel_workers` | Live coding workers on local and fleet hosts |
| `keel_decisions` | Open operator decisions awaiting review |
| `keel_housekeep` | Bounded disk and worktree cleanup candidates (CLI alias: `keel cleanup`) |
| `keel_proposals` | Pending cost-bounded configuration/benchmark proposals |
| `keel_advise` | Read-only fleet and method evidence for advisor review |

#### 3. Redacted session diagnostics

| Tool | Purpose |
| --- | --- |
| `keel_sessions_list` | List recent local harness session transcripts |
| `keel_sessions_search` | Search local harness session transcripts |
| `keel_sessions_read` | Read a bounded local harness session transcript |

### Spec 22 Plain-English CLI Aliases

For interactive terminal workflows, Keel provides plain-English aliases alongside canonical subcommands:
- `keel cleanup` -> `keel housekeep`
- `keel inbox` -> `keel front-door`
- `keel skill-review` -> `keel backpass`

See the individual guides:
- [`codex.md`](codex.md)
- [`claude-code.md`](claude-code.md)
- [`antigravity.md`](antigravity.md)
