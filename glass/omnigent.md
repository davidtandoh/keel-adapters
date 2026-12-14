# Omnigent Adapter (`glass.adapter: omnigent`)

Run **Omnigent** as your multi-agent web workspace ("glass") while **Keel** remains the control plane for host health/admission (`Green / Yellow / Red`), isolated worktree leases, housekeeping, paired experiments, and read-only MCP telemetry.

> Swapping `glass.adapter` between `omnigent`, `t3code`, `herdr`, and `terminal` never alters your `hosts`, governor thresholds, worktree leases, or harness permissions.

## 1. Prerequisites

- Rung 2 (`station`) or Rung 3 (`linux-worker` / multi-host) manifest
- `omnigent` installed and resolvable on `PATH` (probed via `omnigent --version`)
- Optional: `tmux` or `herdr` for attached pane takeover via `session_backend`

## 2. Manifest Recipe (`glass/omnigent.yaml`)

```yaml
schema_version: "2"
rung: 2
hosts:
  station:
    profile: station
    connection: {kind: local}
    capabilities: [core, hygiene, omnigent]
glass:
  adapter: omnigent
session_backend:
  default: tmux
```

## 3. Validate & Render Locally

```sh
keel adapter check --config glass/omnigent.yaml --json
keel adapter render --config glass/omnigent.yaml --json
```

Look for `"status": "ready"` under the `glass` slot when `omnigent` is on `PATH` (`"status": "unavailable"` tells you the binary/SSH probe failed without affecting core fleet health).

## 4. Wire Read-Only Keel MCP Into Omnigent Agents

Add `keel mcp` to the harnesses spawned by Omnigent (Codex CLI / Claude Code / Antigravity) so Omnigent orchestrators can query read-only fleet admission (`keel_router_check`), host pressure, and worker freshness before dispatching parallel workers:

```sh
keel mcp register --config fleet.yaml --harness all --apply
```

See [`harnesses/`](../harnesses/README.md) for per-harness MCP snippets.

## 5. Swapping Away Cleanly

If you later switch to T3 Code or Herdr on the exact same station:
- Change only `glass: { adapter: t3code }` (or `herdr`).
- Run `keel adapter check --config fleet.yaml --json`.
- Your `hosts`, quotas, worktrees, receipts, and housekeeping policies remain unchanged.
