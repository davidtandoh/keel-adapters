# `glass/` — Worker UI & Client Adapters

The `glass` slot selects **which client UI or workspace displays and interacts with workers**, without touching Keel's fleet state, memory governor budgets, worktree leases, or tool permissions.

## Comparison

| Adapter | Probe | Min Rung | Best For |
| --- | --- | --- | --- |
| `terminal` *(default)* | `sh` | Rung 1 | Zero-dependency local terminal & Studio browser control |
| **`omnigent`** | `omnigent --version` | Rung 2 | Full multi-agent web workspace (swarms, threads, workflows + Studio) |
| **`t3code`** | `t3 --version` | Rung 2 | Lightweight multi-agent coding UI swapped cleanly instead of Omnigent |
| **`herdr`** | `herdr --version` | Rung 2 | Unified workspace glass (can also own `session_backend: herdr`) |

## Orthogonal Swap Workflow

1. Copy the desired `glass/*.yaml` snippet into your `fleet.yaml` (note: non-`terminal` glass adapters require `rung: 2` or `3`).
2. Keep or change `session_backend` independently (e.g., `omnigent` + `tmux`, `omnigent` + `rex`, `t3code` + `herdr`, or `t3code` + `tmux`).
3. Keep or override component provenance (`track: upstream` vs `track: fork` via `source_override` in [`components/`](../components/README.md)) independently of which `glass` adapter you pick.
4. Verify locally and cross-check against your Spec 21 lockfile before launching:

```sh
keel adapter check --config glass/omnigent.yaml --json
keel adapter check --config glass/omnigent.yaml --lock components/components.lock.upstream.yaml --json
keel adapter render --config glass/omnigent.yaml --json
```

See the individual setup guides:
- [`glass/omnigent.md`](omnigent.md)
- [`glass/t3code.md`](t3code.md)
- [`glass/herdr.md`](herdr.md)
