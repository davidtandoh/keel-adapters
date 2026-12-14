# Herdr Adapter (`glass.adapter: herdr`)

Use **Herdr** either purely as your `glass` UI (paired with `tmux` panes) or for **both** `glass` and `session_backend`.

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

Verify both configurations with `keel adapter check --config glass/herdr.yaml --json`.
