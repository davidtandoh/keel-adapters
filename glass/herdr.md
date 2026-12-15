# Herdr Adapter (`glass.adapter: herdr`)

Use **Herdr** either purely as your `glass` UI (paired with `tmux` or `rex` panes) or for **both** `glass` and `session_backend`.

## Option A — Herdr Glass + tmux Panes

```yaml
schema_version: "2"
rung: 2
hosts:
  station:
    profile: station
    connection: {kind: local}
    capabilities: [core, hygiene]
glass:
  adapter: herdr
session_backend:
  default: tmux
```

## Option B — Herdr End-to-End (`glass` + `session_backend`)

```yaml
schema_version: "2"
rung: 2
hosts:
  station:
    profile: station
    connection: {kind: local}
    capabilities: [core, hygiene]
glass:
  adapter: herdr
session_backend:
  default: herdr
  herdr_bin: herdr
```

## Validate & Check Lock Alignment

Verify readiness and lockfile alignment against either upstream releases or a fork override:

```sh
keel adapter check --config glass/herdr.yaml --json
keel adapter check --config glass/herdr.yaml --lock components/components.lock.upstream.yaml --json
```

To pin Herdr to a maintainer fork instead of upstream without changing your `glass` or `session_backend` topology, use `track: fork` or a top-level `source_override.herdr` entry in `fleet.yaml` (keyed by component name, not per-host; see [`components/components.lock.fork-override.yaml`](../components/components.lock.fork-override.yaml) and [`components/fleet-source-override.yaml`](../components/fleet-source-override.yaml)). Lockfile `applies_to.profiles` uses manifest host profile labels (`station`, `linux_worker`, `laptop`), whereas `keel init --profile` accepts `laptop | station | worker`.
