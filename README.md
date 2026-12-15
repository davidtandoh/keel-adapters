# `keel-adapters` — Pluggable Glass, Session, Components, Knowledge, Harness & Tracing Recipes

Drop-in configuration recipes, Spec 21 component pin examples, setup guides, and a standalone loopback OTLP redacting filter for [Keel](https://github.com/davidtandoh/keel) (`v0.1.1+`).

**Orthogonal by design:** swap your worker UI (`glass`) between **Omnigent**, **T3 Code**, **Herdr**, and **Terminal** — or swap your pane manager (`session_backend`, including `tmux`, `herdr`, and the [Rex loopback session guide](session-backend/rex.md)), pin provenance (`track: upstream | fork`), knowledge store, and tracing stack — without changing fleet health rules, governor budgets, worktree leases, or tool permissions.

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
| [`components/`](components/README.md) | Spec 21 `components.lock` v2 (`upstream` vs `fork` + `source_override`) & `mise.fleet.toml` baseline |
| [`glass/`](glass/README.md) | `omnigent`, `t3code`, `herdr`, `terminal` configs + lock-alignment guides |
| [`session-backend/`](session-backend/README.md) | `tmux`, `herdr`, [`rex`](session-backend/rex.md) (Rex loopback session guide + mobile Tailscale pairing), `none` |
| [`knowledge/`](knowledge/README.md) | `git-markdown-fts`, `obsidian-vault`, `external-mcp` (`proposal-first` writes) |
| [`harnesses/`](harnesses/README.md) | Claude Code, Codex CLI, and Antigravity rule sync & 12 read-only MCP tools |
| [`front-door/`](front-door/README.md) | Opt-in read-only front-door pattern (`enabled: false` default; `keel inbox` alias) |
| [`tracing/`](tracing/README.md) | Optional `otlp-collector-filter.yaml`, `mlflow-local.yaml`, `otlp_redacting_filter.py`, `systemd` & `launchd` units |

---

## Verified Quick Commands (`keel v0.1.1+`)

### Wire Read-Only Keel MCP (`keel_governor_status` + 11 Diagnostic Tools)

```sh
claude mcp add keel -- keel mcp --config ~/.config/keel/fleet.yaml
codex mcp add keel -- keel mcp --config ~/.config/keel/fleet.yaml
agy mcp add keel -- keel mcp --config ~/.config/keel/fleet.yaml
```

> Omit `--config ~/.config/keel/fleet.yaml` if you have not created a `fleet.yaml` manifest yet.

### Spec 22 Plain-English CLI Aliases

- `keel cleanup` (`keel housekeep`) — preview/reclaim bounded disk and worktree candidates
- `keel inbox` (`keel front-door`) — inspect the configured relay and aggregate outbox
- `keel skill-review` (`keel backpass`) — analyze offline receipts for skill decay and knowledge candidates

### Validate Every Recipe & Pin Locally

Run deterministic schema, Spec 21 `components.lock` v2 pin validation, and `source_override` checks (safe in clean CI without external UI binaries on `PATH`):

```sh
sh scripts/validate-adapters.sh
```

To also run `--lock` alignment probes that require external UI binaries (`omnigent`, `herdr`) on `PATH`:

```sh
KEEL_BIN=/path/to/keel sh scripts/validate-adapters.sh --live-probes
```

Or run individual checks directly:

```sh
keel adapter check --config fleet.yaml --lock components/components.lock.upstream.yaml --json
keel adapter render --config fleet.yaml --json
keel component check-pins --lock components/components.lock.upstream.yaml --json           # offline lockfile syntax/pin check (results: [])
keel component check-pins --lock components/components.lock.upstream.yaml --config fleet.yaml --json  # host convergence & drift check
keel component sync --config fleet.yaml --lock components/components.lock.upstream.yaml --dry-run --json
```
