#!/usr/bin/env bash
set -euo pipefail
MODE="dry-run"; CI=false; VERBOSE=false
for arg in "$@"; do
  case "$arg" in
    --dry-run) MODE="dry-run";; --execute) MODE="execute";; --verify-only) MODE="verify-only";; --ci) CI=true;; --verbose) VERBOSE=true;;
    *) echo "Unknown flag: $arg"; exit 2;;
  esac
done
log(){ echo "[$(date +%H:%M:%S)] $*"; }
fail(){ echo "ERROR: $*" >&2; exit 1; }
OUT=".skill-flutter-upgrade.report.txt"

log "DISCOVER"
{
  command -v flutter >/dev/null && flutter --version || echo "flutter missing"
  [ -f pubspec.yaml ] && echo "pubspec.yaml present" || echo "pubspec.yaml missing"
  [ -f melos.yaml ] && echo "melos.yaml present" || true
  [ -f analysis_options.yaml ] && echo "analysis_options.yaml present" || true
} | tee "$OUT"

log "PLAN"
echo "SDK/channel check -> optional flutter upgrade -> pub get -> analyze/test/build" | tee -a "$OUT"

if [ "$MODE" = "execute" ]; then
  log "EXECUTE"
  git diff --quiet || fail "Working tree is dirty"
  command -v flutter >/dev/null || fail "flutter missing"
  flutter upgrade
  flutter pub get
fi

log "VERIFY"
if command -v flutter >/dev/null && [ -f pubspec.yaml ]; then
  flutter --version
  flutter pub get || true
  dart format --output=none --set-exit-if-changed . || true
  flutter analyze || true
  flutter test || true
else
  echo "Flutter project not detected; verify skipped" | tee -a "$OUT"
fi

log "REPORT"
echo "Flutter upgrade workflow complete. Review analyzer/test output for migration tasks." | tee -a "$OUT"
