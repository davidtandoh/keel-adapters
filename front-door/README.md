# `front-door/` — Opt-In Read-Only Diagnostics Front Door

`front_door` exposes a narrow read-only status/inbox endpoint (`enabled: false` by default). It carries **zero shell, file-write, or host mutation permissions**.

See [`disabled-default.yaml`](disabled-default.yaml) for the explicit manifest block.
