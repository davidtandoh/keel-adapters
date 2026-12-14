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

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
count=0

for yaml in "$ROOT"/glass/*.yaml \
            "$ROOT"/session-backend/*.yaml \
            "$ROOT"/knowledge/*.yaml \
            "$ROOT"/front-door/*.yaml \
            "$ROOT"/tracing/*.yaml; do
  [ -f "$yaml" ] || continue
  "$KEEL_BIN" adapter check --config "$yaml" --json >/dev/null
  printf 'OK  %s\n' "${yaml#"$ROOT"/}"
  count=$((count + 1))
done

python3 -B -c "import pathlib, sys; p = pathlib.Path(sys.argv[1]); compile(p.read_text(encoding='utf-8'), str(p), 'exec')" "$ROOT/tracing/otlp_redacting_filter.py"
printf 'OK  tracing/otlp_redacting_filter.py (syntax check)\n'
printf 'Validated %d adapter recipe manifests.\n' "$count"
