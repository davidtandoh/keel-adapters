#!/bin/sh
set -eu

KEEL_BIN="${KEEL_BIN:-keel}"
if ! command -v "$KEEL_BIN" >/dev/null 2>&1; then
  if [ -x "$HOME/.local/bin/keel" ]; then
    KEEL_BIN="$HOME/.local/bin/keel"
  else
    printf 'error: keel binary not found on PATH (set KEEL_BIN=/path/to/keel)\n' >&2
    exit 1
  fi
fi

ROOT="$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)"
manifest_count=0
lock_count=0
alignment_count=0

for yaml in "$ROOT"/glass/*.yaml \
            "$ROOT"/session-backend/*.yaml \
            "$ROOT"/knowledge/*.yaml \
            "$ROOT"/front-door/*.yaml \
            "$ROOT"/tracing/*.yaml \
            "$ROOT"/components/fleet-*.yaml; do
  [ -f "$yaml" ] || continue
  "$KEEL_BIN" adapter check --config "$yaml" --json >/dev/null
  printf 'OK  %s\n' "${yaml#"$ROOT"/}"
  manifest_count=$((manifest_count + 1))
done

for lock in "$ROOT"/components/components.lock*.yaml; do
  [ -f "$lock" ] || continue
  "$KEEL_BIN" component check-pins --lock "$lock" --json >/dev/null
  printf 'OK  %s (check-pins)\n' "${lock#"$ROOT"/}"
  lock_count=$((lock_count + 1))
done

"$KEEL_BIN" adapter check \
  --config "$ROOT/glass/omnigent.yaml" \
  --lock "$ROOT/components/components.lock.upstream.yaml" \
  --json >/dev/null
printf 'OK  glass/omnigent.yaml <-> components/components.lock.upstream.yaml (lock-alignment)\n'
alignment_count=$((alignment_count + 1))

"$KEEL_BIN" adapter check \
  --config "$ROOT/components/fleet-source-override.yaml" \
  --lock "$ROOT/components/components.lock.fork-override.yaml" \
  --json >/dev/null
printf 'OK  components/fleet-source-override.yaml <-> components/components.lock.fork-override.yaml (lock-alignment)\n'
alignment_count=$((alignment_count + 1))

python3 -B -c "import pathlib, sys; p = pathlib.Path(sys.argv[1]); compile(p.read_text(encoding='utf-8'), str(p), 'exec')" "$ROOT/tracing/otlp_redacting_filter.py"
printf 'OK  tracing/otlp_redacting_filter.py (syntax check)\n'
printf 'Validated %d adapter recipe manifests, %d lockfiles, and %d lock-alignment pairs.\n' \
  "$manifest_count" "$lock_count" "$alignment_count"
