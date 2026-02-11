#!/usr/bin/env bash
set -euo pipefail
MODE="dry-run"; CI=false; VERBOSE=false
for arg in "$@"; do
  case "$arg" in
    --dry-run) MODE="dry-run";;
    --execute) MODE="execute";;
    --verify-only) MODE="verify-only";;
    --ci) CI=true;;
    --verbose) VERBOSE=true;;
    *) echo "Unknown flag: $arg"; exit 2;;
  esac
done
log(){ echo "[$(date +%H:%M:%S)] $*"; }
OUT=".skill-flutter-test-focus.report.txt"

log "DISCOVER"
{
  command -v flutter >/dev/null && flutter --version || echo "flutter missing"
  [ -d test ] && echo "test directory present" || echo "test directory missing"
  git diff --name-only HEAD~1..HEAD 2>/dev/null || true
} | tee "$OUT"

log "PLAN"
echo "Run targeted tests for changed areas, then optional full test suite" | tee -a "$OUT"

log "EXECUTE"
if command -v flutter >/dev/null && [ -d test ]; then
  CHANGED_TESTS=$(git diff --name-only -- '*.dart' | rg '^test/.*_test\.dart$' || true)
  if [ -n "$CHANGED_TESTS" ]; then
    while IFS= read -r t; do
      [ -n "$t" ] && flutter test "$t" || true
    done <<< "$CHANGED_TESTS"
  else
    echo "No changed test files detected" | tee -a "$OUT"
  fi
  if [ "$MODE" = "execute" ] || [ "$MODE" = "verify-only" ]; then
    flutter test || true
  fi
else
  echo "Flutter project/test directory not detected; skipped" | tee -a "$OUT"
fi

log "VERIFY"
echo "Test focus run complete" | tee -a "$OUT"

log "REPORT"
echo "Use this skill in daily loops before full CI" | tee -a "$OUT"
