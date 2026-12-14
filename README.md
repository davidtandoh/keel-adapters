# `keel-adapters` — Pluggable Glass, Session, Knowledge, Harness & Tracing Recipes

Drop-in configuration recipes, setup guides, and a standalone loopback OTLP redacting filter for [Keel](https://github.com/davidtandoh/keel).

**Orthogonal by design:** swap your worker UI (`glass`) between **Omnigent**, **T3 Code**, **Herdr**, and **Terminal** — or swap your pane manager (`session_backend`), knowledge store, and tracing stack — without changing fleet health rules, governor budgets, worktree leases, or tool permissions.

---

## Featured Glass Integrations

| Companion | Config | Guide | Role |
| --- | --- | --- | --- |
| **Omnigent** | [`glass/omnigent.yaml`](glass/omnigent.yaml) | [`glass/omnigent.md`](glass/omnigent.md) | Full multi-agent web workspace paired with Keel's governor & read-only MCP |
| **T3 Code** | [`glass/t3code.yaml`](glass/t3code.yaml) | [`glass/t3code.md`](glass/t3code.md) | Lightweight multi-agent coding UI swapped cleanly for Omnigent or Terminal |
| **Herdr** | [`glass/herdr.yaml`](glass/herdr.yaml) | [`glass/herdr.md`](glass/herdr.md) | Workspace UI and/or unified session pane multiplexer |
| **Terminal** | [`glass/terminal.yaml`](glass/terminal.yaml) | [`glass/README.md`](glass/README.md) | Zero-dependency Rung 1 default shell + Keel Studio |

---

## All Adapter Slots & Guides

| Directory | Contents |
| --- | --- |
| [`glass/`](glass/README.md) | `omnigent`, `t3code`, `herdr`, `terminal` configs + integration guides |
| [`session-backend/`](session-backend/README.md) | `tmux`, `herdr`, `rex`, `none` (watch -> lease takeover -> handback) |
| [`knowledge/`](knowledge/README.md) | `git-markdown-fts`, `obsidian-vault`, `external-mcp` (`proposal-first` writes) |
| [`harnesses/`](harnesses/README.md) | Codex CLI, Claude Code, and Antigravity rule sync & read-only MCP setup |
| [`front-door/`](front-door/README.md) | Opt-in read-only front-door pattern (`enabled: false` default) |
| [`tracing/`](tracing/README.md) | Optional `otlp-collector-filter.yaml`, `mlflow-local.yaml`, `otlp_redacting_filter.py`, `systemd` & `launchd` units |

---

## Validate Every Recipe Locally

All YAML manifests in this repository validate cleanly against Keel's schema (`keel adapter check`):

```sh
sh scripts/validate-adapters.sh
```

Or validate a single file after merging it into your `fleet.yaml`:

```sh
keel adapter check --config fleet.yaml --json
keel adapter render --config fleet.yaml --json
```
