#!/bin/sh
set -eu

live_probes=0
while [ "$#" -gt 0 ]; do
  case "$1" in
    --live-probes)
      live_probes=1
      ;;
    -h|--help)
      printf 'Usage: %s [--live-probes]\n' "$0"
      printf '  Default: deterministic schema, pin, and source_override checks (safe in clean CI).\n'
      printf '  --live-probes: also run lock-alignment checks requiring external UI binaries on PATH.\n'
      exit 0
      ;;
    *)
      printf 'error: unknown argument: %s\n' "$1" >&2
      printf 'Usage: %s [--live-probes]\n' "$0" >&2
      exit 1
      ;;
  esac
  shift
done

if [ "${KEEL_BIN+set}" = "set" ]; then
  if [ -z "$KEEL_BIN" ]; then
    printf 'error: KEEL_BIN is set to an empty value\n' >&2
    exit 1
  fi
  if [ ! -x "$KEEL_BIN" ] && ! command -v "$KEEL_BIN" >/dev/null 2>&1; then
    printf 'error: KEEL_BIN=%s is missing or not executable\n' "$KEEL_BIN" >&2
    exit 1
  fi
else
  if command -v keel >/dev/null 2>&1; then
    KEEL_BIN="keel"
  elif [ -x "$HOME/.local/bin/keel" ]; then
    KEEL_BIN="$HOME/.local/bin/keel"
  else
    printf 'error: keel binary not found on PATH (set KEEL_BIN=/path/to/keel)\n' >&2
    exit 1
  fi
fi

"$KEEL_BIN" --version

ROOT="$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)"
manifest_count=0
lock_count=0
deterministic_count=0
live_count=0

run_json_check() {
  _label="$1"
  shift
  if ! _out=$("$@" 2>&1); then
    printf 'FAIL %s\n%s\n' "$_label" "$_out" >&2
    exit 1
  fi
}

for yaml in "$ROOT"/glass/*.yaml \
            "$ROOT"/session-backend/*.yaml \
            "$ROOT"/knowledge/*.yaml \
            "$ROOT"/front-door/*.yaml \
            "$ROOT"/tracing/*.yaml \
            "$ROOT"/components/fleet-*.yaml; do
  [ -f "$yaml" ] || continue
  _rel="${yaml#"$ROOT"/}"
  run_json_check "$_rel" "$KEEL_BIN" adapter check --config "$yaml" --json
  printf 'OK  %s\n' "$_rel"
  manifest_count=$((manifest_count + 1))
done

for lock in "$ROOT"/components/components.lock*.yaml; do
  [ -f "$lock" ] || continue
  _rel="${lock#"$ROOT"/}"
  run_json_check "$_rel (check-pins)" "$KEEL_BIN" component check-pins --lock "$lock" --json
  printf 'OK  %s (check-pins)\n' "$_rel"
  lock_count=$((lock_count + 1))
done

run_json_check \
  "glass/terminal.yaml <-> components/components.lock.upstream.yaml (deterministic lock-check)" \
  "$KEEL_BIN" adapter check \
  --config "$ROOT/glass/terminal.yaml" \
  --lock "$ROOT/components/components.lock.upstream.yaml" \
  --json
printf 'OK  glass/terminal.yaml <-> components/components.lock.upstream.yaml (deterministic lock-check)\n'
deterministic_count=$((deterministic_count + 1))

run_json_check \
  "components/fleet-source-override.yaml (override-parse)" \
  "$KEEL_BIN" adapter check \
  --config "$ROOT/components/fleet-source-override.yaml" \
  --json
_override_plan=$("$KEEL_BIN" component sync \
  --config "$ROOT/components/fleet-source-override.yaml" \
  --lock "$ROOT/components/components.lock.fork-override.yaml" \
  --dry-run --json 2>&1) || {
  printf 'FAIL components/fleet-source-override.yaml (override dry-run)\n%s\n' "$_override_plan" >&2
  exit 1
}
printf '%s' "$_override_plan" | python3 -B -c '
import json, sys
data = json.load(sys.stdin)
targets = {t["tool"]: t for t in data.get("targets", [])}
assert targets.get("omnigent", {}).get("effective_track") == "fork", targets.get("omnigent")
assert targets.get("omnigent", {}).get("effective_source_url") == "https://example.org/team-override/omnigent.git", targets.get("omnigent")
assert targets.get("herdr", {}).get("effective_track") == "upstream", targets.get("herdr")
assert targets.get("herdr", {}).get("effective_source_url") == "https://example.org/upstream/herdr.git", targets.get("herdr")
'
printf 'OK  components/fleet-source-override.yaml (source_override resolved)\n'
deterministic_count=$((deterministic_count + 1))

if [ "$live_probes" -eq 1 ]; then
  run_json_check \
    "glass/omnigent.yaml <-> components/components.lock.upstream.yaml (live lock-alignment)" \
    "$KEEL_BIN" adapter check \
    --config "$ROOT/glass/omnigent.yaml" \
    --lock "$ROOT/components/components.lock.upstream.yaml" \
    --json
  printf 'OK  glass/omnigent.yaml <-> components/components.lock.upstream.yaml (live lock-alignment)\n'
  live_count=$((live_count + 1))

  run_json_check \
    "components/fleet-source-override.yaml <-> components/components.lock.fork-override.yaml (live lock-alignment)" \
    "$KEEL_BIN" adapter check \
    --config "$ROOT/components/fleet-source-override.yaml" \
    --lock "$ROOT/components/components.lock.fork-override.yaml" \
    --json
  printf 'OK  components/fleet-source-override.yaml <-> components/components.lock.fork-override.yaml (live lock-alignment)\n'
  live_count=$((live_count + 1))
fi

python3 -B -c "import pathlib, sys; p = pathlib.Path(sys.argv[1]); compile(p.read_text(encoding='utf-8'), str(p), 'exec')" "$ROOT/tracing/otlp_redacting_filter.py"
printf 'OK  tracing/otlp_redacting_filter.py (syntax check)\n'
printf 'Validated %d adapter recipe manifests, %d lockfiles, %d deterministic checks, and %d live-probe lock-alignment pairs.\n' \
  "$manifest_count" "$lock_count" "$deterministic_count" "$live_count"
