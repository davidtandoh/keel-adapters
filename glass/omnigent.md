# Omnigent Adapter (`glass.adapter: omnigent`)

Run **Omnigent** as your multi-agent web workspace ("glass") while **Keel** remains the control plane for host health/admission (`Green / Yellow / Red`), isolated worktree leases, housekeeping (`keel cleanup`), paired experiments, and read-only MCP telemetry.

> Swapping `glass.adapter` between `omnigent`, `t3code`, `herdr`, and `terminal` never alters your `hosts`, governor thresholds, worktree leases, or harness permissions.

## 1. Prerequisites

- Rung 2 (`station`) or Rung 3 (`linux_worker` / multi-host) manifest (`applies_to.profiles` in Spec 21 lockfiles uses `station`, `linux_worker`, `laptop`; `keel init --profile` accepts `laptop | station | worker`)
- `omnigent` installed and resolvable on `PATH` (probed via `omnigent --version`)
- Optional: `tmux`, `herdr`, or `rex` for attached pane takeover via `session_backend`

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

## 3. Validate, Render & Check Lock Alignment

```sh
keel adapter check --config glass/omnigent.yaml --json
keel adapter check --config glass/omnigent.yaml --lock components/components.lock.upstream.yaml --json
keel adapter render --config glass/omnigent.yaml --json
```

Look for `"status": "ready"` under the `glass` slot when `omnigent` is on `PATH` (`"status": "unavailable"` tells you the binary/SSH probe failed without affecting core fleet health), and `"status": "aligned"` under `adapter_alignment` when `omnigent` matches your Spec 21 lockfile.

### Tracking Upstream vs. Fork Orthogonally

Pinning **where** `omnigent` comes from (`track: upstream` vs `track: fork`) is orthogonal to selecting `glass.adapter: omnigent`. To run a maintainer fork without rewriting your adapter layout, pair `components/components.lock.fork-override.yaml` with a top-level `source_override` map in `fleet.yaml` (keyed by component name, not per-host; see [`components/fleet-source-override.yaml`](../components/fleet-source-override.yaml)) and validate:

```sh
keel adapter check --config components/fleet-source-override.yaml --lock components/components.lock.fork-override.yaml --json
```

## 4. Wire Read-Only Keel MCP Into Omnigent Agents

Add `keel mcp` to the harnesses spawned by Omnigent so orchestrators can query read-only machine readiness (`keel_governor_status`), host pressure, and worker freshness before dispatching parallel workers:

```sh
# Claude Code
claude mcp add keel -- keel mcp --config ~/.config/keel/fleet.yaml

# Codex CLI
codex mcp add keel -- keel mcp --config ~/.config/keel/fleet.yaml

# Antigravity
agy mcp add keel -- keel mcp --config ~/.config/keel/fleet.yaml
```

> Omit `--config ~/.config/keel/fleet.yaml` if you have not created a `fleet.yaml` manifest yet.

All 12 `keel mcp` tools (`keel_status`, `keel_doctor`, `keel_inspect`, `keel_governor_status`, `keel_advise`, `keel_decisions`, `keel_housekeep`, `keel_workers`, `keel_proposals`, `keel_sessions_list`, `keel_sessions_search`, `keel_sessions_read`) are strictly read-only. See [`harnesses/`](../harnesses/README.md) for details.

## 5. Swapping Away Cleanly

If you later switch to T3 Code or Herdr on the exact same station:
- Change only `glass: { adapter: t3code }` (or `herdr`).
- Run `keel adapter check --config fleet.yaml --lock components/components.lock.upstream.yaml --json`.
- Your `hosts`, quotas, worktrees, receipts, and housekeeping policies remain unchanged.
