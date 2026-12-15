# `harnesses/` — Coding Agent Harness Guides

Keel supports **Codex CLI**, **Claude Code**, and **Antigravity** out of the box (plus custom harnesses under `harnesses:` in `fleet.yaml`).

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

### Available Read-Only MCP Tools (12 Tools)

`keel mcp` exposes 12 read-only diagnostic tools (zero write, shell, or dispatch mutation permissions):

| Tool | Purpose |
| --- | --- |
| `keel_governor_status` | **Machine readiness before dispatch** (`Green` / `Yellow` / `Red` pressure & headroom) |
| `keel_status` | Hardware, host connectivity, and tool inventory across the fleet |
| `keel_doctor` | Prerequisites, resource pressure, and config validity checks |
| `keel_inspect` | Local and SSH host hygiene findings |
| `keel_advise` | Read-only fleet and method evidence for advisor review |
| `keel_decisions` | Open operator decisions awaiting review |
| `keel_housekeep` | Bounded disk and worktree cleanup candidates (CLI alias: `keel cleanup`) |
| `keel_workers` | Live coding workers on local and fleet hosts |
| `keel_proposals` | Pending cost-bounded configuration/benchmark proposals |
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
