# T3 Code Adapter (`glass.adapter: t3code`)

Use **T3 Code** as a lightweight coding UI / workspace (`glass`) instead of Omnigent or Terminal, while keeping Keel's fleet governor, isolated worktrees, MCP diagnostics, and `session_backend` intact.

## 1. Prerequisites

- Rung 2 or Rung 3 manifest (`rung >= 2`, e.g., `station` or `linux_worker` host profile; `keel init --profile` accepts `laptop | station | worker`)
- `t3` CLI available on `PATH` (`t3 --version`)

## 2. Manifest Recipe (`glass/t3code.yaml`)

```yaml
schema_version: "2"
rung: 2
hosts:
  station:
    profile: station
    connection: {kind: local}
    capabilities: [core, hygiene]
glass:
  adapter: t3code
session_backend:
  default: auto # resolves to herdr or tmux independently of T3 Code
```

## 3. Validate & Check Lock Alignment

```sh
keel adapter check --config glass/t3code.yaml --json
keel adapter check --config glass/t3code.yaml --lock components/components.lock.upstream.yaml --json
```

Notice you can swap `glass.adapter: t3code` ↔ `glass.adapter: omnigent` ↔ `glass.adapter: herdr` orthogonally while holding `session_backend` and `method` constant. Provenance (`track: upstream` vs `track: fork` via `source_override` in [`components/`](../components/README.md)) is likewise independent of the `glass` choice.
