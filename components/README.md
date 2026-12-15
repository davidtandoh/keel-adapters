# `components/` — Spec 21 Pin Governance & `mise` Delegation

Keel separates **general CLI tool baselines** from **pinned fleet sidecars and adapters**:

- **CLI tool baselines (`mise.fleet.toml`):** Cross-machine developer utilities (`uv`, `ruff`, `shellcheck`, `node`, `pnpm`, `gh`, `ripgrep`/`rg`, `jq`) stay in `mise.toml` so `mise` manages runtimes and everyday CLIs across macOS and Linux hosts without bloating `fleet.yaml`.
- **Pinned sidecars & adapters (`components.lock` v2):** Keel-governed binaries (`keel`, `omnigent`, `t3code`, `herdr`) declare `schema_version: "2"`, explicit provenance (`track: upstream` or `track: fork`), health probes, and host-specific package owners (`release_archive | mise | agent-kit | wrapper`).
- **Host profile labels:** Lockfile `applies_to.profiles` uses manifest host profile labels (`station`, `linux_worker`, `laptop`), whereas `keel init --profile` accepts `laptop | station | worker`.

---

## Upstream vs. Fork Tracks (`track: upstream | fork`)

- **`track: upstream`** ([`components.lock.upstream.yaml`](components.lock.upstream.yaml)): Tracks official upstream releases (`upstream:` + `sha256:`).
- **`track: fork`** ([`components.lock.fork-override.yaml`](components.lock.fork-override.yaml)): Tracks a maintainer fork (`fork:` + pinned `commit:`) alongside `upstream:` reference metadata. Fork-tracked components **never** silently fall back to upstream if `fork:` is missing.
- **Top-level `source_override`** ([`fleet-source-override.yaml`](fleet-source-override.yaml)): `source_override` is a top-level map keyed by component name in `fleet.yaml` (one effective source per component in that fleet manifest; `Host` has no `source_override` field). In [`fleet-source-override.yaml`](fleet-source-override.yaml), `omnigent` overrides the fork URL to `https://example.org/team-override/omnigent.git` and `herdr` switches back to `track: upstream` against [`components.lock.fork-override.yaml`](components.lock.fork-override.yaml). Never embed credentials in `source_override` URLs.

---

## Validate Pins & Adapter Alignment

`keel component check-pins --lock ... --json` without `--config` validates lockfile syntax and pins offline (`results: []`), whereas passing `--config fleet.yaml` checks host convergence and drift across declared hosts:

```sh
# Offline lockfile syntax & pin validation (results: []):
keel component check-pins --lock components/components.lock.upstream.yaml --json

# Host convergence & drift check against a fleet manifest:
keel component check-pins --lock components/components.lock.fork-override.yaml --config components/fleet-source-override.yaml --json
```

Cross-check that your selected `glass` / `session_backend` adapters match the pinned lockfile:

```sh
keel adapter check --config glass/omnigent.yaml --lock components/components.lock.upstream.yaml --json
keel adapter check --config components/fleet-source-override.yaml --lock components/components.lock.fork-override.yaml --json
```

---

## Hash-Verified Upgrades (`keel component sync`)

> **Preview-only samples:** The sample lockfiles in this directory use placeholder `example.org` URLs and checksums; keep them strictly preview-only (`check-pins` / `--dry-run`) until replaced with real release URLs, commits, and SHA-256 digests.

Keel delegates actual package installation to each host's declared `owner` while enforcing two-phase plan hash verification and all-host safety preflight:

```sh
# 1. Preview an upgrade plan and inspect its plan_sha256:
keel component sync --config fleet.yaml --lock components/components.lock.upstream.yaml --dry-run --json

# 2. Optionally write a local plan receipt only (no installs):
keel component sync --config fleet.yaml --lock components/components.lock.upstream.yaml --apply --json

# 3. Check all-host health and delegate upgrades to host owners using the exact plan_sha256:
keel component sync --config fleet.yaml --lock components/components.lock.upstream.yaml --execute --plan-hash <plan_sha256>
```

---

## Files in This Directory

| File | Purpose |
| --- | --- |
| [`components.lock.upstream.yaml`](components.lock.upstream.yaml) | Spec 21 v2 preview-only lockfile tracking upstream releases (`keel`, `omnigent`, `t3code`, `herdr`) |
| [`components.lock.fork-override.yaml`](components.lock.fork-override.yaml) | Spec 21 v2 preview-only lockfile showing `track: fork` (`omnigent`, `herdr`) alongside upstream pins |
| [`fleet-source-override.yaml`](fleet-source-override.yaml) | Sample `fleet.yaml` exercising top-level `source_override` against `components.lock.fork-override.yaml` |
| [`mise.fleet.toml`](mise.fleet.toml) | Cross-machine `mise.toml` baseline (`uv`, `ruff`, `shellcheck`, `node`, `pnpm`, `gh`, `rg`, `jq`) |
