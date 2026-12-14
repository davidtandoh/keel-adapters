# `tracing/` — Optional Bounded OTLP Redactor & Trace Store

Tracing is **100% optional** in Keel (`Rung 1` needs zero collector or database). When enabled on Rung 2/3:

- **Redacting proxy (`otlp_redacting_filter.py`):** Listens on `127.0.0.1:4318`, strips `Bearer`, `sk-`, `ghp_`, `AKIA`, and PEM private-key tokens, drops noisy poll-only spans (`status`/`health`/`ping`), and forwards with strict timeouts so an offline collector never stalls agents.
- **Bounded retention:** Always configure `retention_max_gb` and `spool_max_mb` so SQLite/MLflow trace stores cannot exhaust host disk.

## Service Examples

- **Linux (`systemd`):** [`systemd/keel-otlp-filter.service`](systemd/keel-otlp-filter.service)
- **macOS (`launchd`):** [`launchd/io.keel.otlp-filter.plist`](launchd/io.keel.otlp-filter.plist)
- **Manifest configs:** [`otlp-collector-filter.yaml`](otlp-collector-filter.yaml) (generic OTLP collector) and [`mlflow-local.yaml`](mlflow-local.yaml) (MLflow UI + collector).
