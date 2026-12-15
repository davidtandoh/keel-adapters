# `components/` — Spec 21 Pin Governance & `mise` Delegation

Keel separates **general CLI tool baselines** from **pinned fleet sidecars and adapters**:

- **CLI tool baselines (`mise.fleet.toml`):** Cross-machine developer utilities (`uv`, `ruff`, `shellcheck`, `node`, `pnpm`, `gh`, `ripgrep`/`rg`, `jq`) stay in `mise.toml` so `mise` manages runtimes and everyday CLIs across macOS and Linux hosts without bloating `fleet.yaml`.
- **Pinned sidecars & adapters (`components.lock` v2):** Keel-governed binaries (`keel`, `omnigent`, `t3code`, `herdr`) declare `schema_version: "2"`, explicit provenance (`track: upstream` or `track: fork`), health probes, and host-specific package owners (`release_archive | mise | agent-kit | wrapper`).

---

## Upstream vs. Fork Tracks (`track: upstream | fork`)

- **`track: upstream`** ([`components.lock.upstream.yaml`](components.lock.upstream.yaml)): Tracks official upstream releases (`upstream:` + `sha256:`).
- **`track: fork`** ([`components.lock.fork-override.yaml`](components.lock.fork-override.yaml)): Tracks a maintainer fork (`fork:` + pinned `commit:`) alongside `upstream:` reference metadata. Fork-tracked components **never** silently fall back to upstream if `fork:` is missing.
- **Per-host `source_override`** ([`fleet-source-override.yaml`](fleet-source-override.yaml)): Override `track` and `fork` URLs in your private `fleet.yaml` (without embedding credentials) when testing a fork on a station or switching back to upstream cleanly.

---

## Validate Pins & Adapter Alignment

Validate a lockfile standalone or paired with your `fleet.yaml`:

```sh
keel component check-pins --lock components/components.lock.upstream.yaml --json
keel component check-pins --lock components/components.lock.fork-override.yaml --config components/fleet-source-override.yaml --json
```

Cross-check that your selected `glass` / `session_backend` adapters match the pinned lockfile:

```sh
keel adapter check --config glass/omnigent.yaml --lock components/components.lock.upstream.yaml --json
keel adapter check --config components/fleet-source-override.yaml --lock components/components.lock.fork-override.yaml --json
```

---

## Hash-Verified Upgrades (`keel component sync`)

Keel delegates actual package installation to each host's declared `owner` while enforcing two-phase plan hash verification and all-host safety preflight:

```sh
# 1. Compute an upgrade plan and inspect its plan_sha256:
keel component sync --config fleet.yaml --lock components/components.lock.upstream.yaml --dry-run --json

# 2. Execute only after verifying the exact plan_sha256:
keel component sync --config fleet.yaml --lock components/components.lock.upstream.yaml --execute --plan-hash <plan_sha256>
```

---

## Files in This Directory

| File | Purpose |
| --- | --- |
| [`components.lock.upstream.yaml`](components.lock.upstream.yaml) | Spec 21 v2 lockfile tracking upstream releases (`keel`, `omnigent`, `t3code`, `herdr`) |
| [`components.lock.fork-override.yaml`](components.lock.fork-override.yaml) | Spec 21 v2 lockfile showing `track: fork` (`omnigent`, `herdr`) alongside upstream pins |
| [`fleet-source-override.yaml`](fleet-source-override.yaml) | Sample `fleet.yaml` exercising `source_override` against `components.lock.fork-override.yaml` |
| [`mise.fleet.toml`](mise.fleet.toml) | Cross-machine `mise.toml` baseline (`uv`, `ruff`, `shellcheck`, `node`, `pnpm`, `gh`, `rg`, `jq`) |
