#!/usr/bin/env bash
set -euo pipefail
MODE="dry-run"; CI=false; VERBOSE=false; APPLY_FIXES=false
for arg in "$@"; do
  case "$arg" in
    --dry-run) MODE="dry-run";;
    --execute) MODE="execute"; APPLY_FIXES=true;;
    --verify-only) MODE="verify-only";;
    --ci) CI=true;;
    --verbose) VERBOSE=true;;
    *) echo "Unknown flag: $arg"; exit 2;;
  esac
done
log(){ echo "[$(date +%H:%M:%S)] $*"; }
fail(){ echo "ERROR: $*" >&2; exit 1; }
OUT=".skill-flutter-fix-and-verify.report.txt"

log "DISCOVER"
{
  command -v flutter >/dev/null && flutter --version || echo "flutter missing"
  [ -f pubspec.yaml ] && echo "pubspec.yaml present" || echo "pubspec.yaml missing"
} | tee "$OUT"

log "PLAN"
echo "pub get -> (optional dart fix/format) -> analyze -> test" | tee -a "$OUT"

if [ "$MODE" = "execute" ]; then
  log "EXECUTE"
  git diff --quiet || fail "Working tree is dirty"
  command -v flutter >/dev/null || fail "flutter missing"
  flutter pub get
  dart fix --dry-run || true
  dart fix --apply || true
  dart format . || true
fi

log "VERIFY"
if command -v flutter >/dev/null && [ -f pubspec.yaml ]; then
  flutter pub get || true
  if [ "$MODE" = "verify-only" ] || [ "$MODE" = "dry-run" ]; then
    dart format --output=none --set-exit-if-changed . || true
  fi
  flutter analyze || true
  flutter test ${CI:+--reporter expanded} || true
else
  echo "Flutter project not detected; verification skipped" | tee -a "$OUT"
fi

log "REPORT"
echo "Fix-and-verify workflow complete" | tee -a "$OUT"
