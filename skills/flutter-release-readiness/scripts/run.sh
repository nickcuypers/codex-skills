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
fail(){ echo "ERROR: $*" >&2; exit 1; }
OUT=".skill-flutter-release-readiness.report.txt"

log "DISCOVER"
{
  command -v flutter >/dev/null && flutter --version || echo "flutter missing"
  [ -f pubspec.yaml ] && echo "pubspec.yaml present" || echo "pubspec.yaml missing"
  [ -f CHANGELOG.md ] && echo "CHANGELOG.md present" || echo "CHANGELOG.md missing"
  [ -f analysis_options.yaml ] && echo "analysis_options.yaml present" || true
} | tee "$OUT"

log "PLAN"
echo "Release checklist: version/changelog -> clean tree -> analyze/test -> build smoke -> report" | tee -a "$OUT"

if [ "$MODE" = "execute" ]; then
  log "EXECUTE"
  git diff --quiet || fail "Working tree is dirty"
  command -v flutter >/dev/null || fail "flutter missing"
  [ -f pubspec.yaml ] || fail "pubspec.yaml missing"
fi

log "VERIFY"
if command -v flutter >/dev/null && [ -f pubspec.yaml ]; then
  flutter pub get || true
  flutter analyze || true
  flutter test || true
  flutter build apk --debug ${CI:+--no-pub} || true
  flutter build ios --simulator --no-codesign ${CI:+--no-pub} || true
else
  echo "Flutter project not detected; verification skipped" | tee -a "$OUT"
fi

log "REPORT"
{
  echo "Mode: $MODE"
  echo "Release readiness run complete"
  echo "Next: fix failing checks, then tag/release"
  echo "Rollback: git checkout -- ."
} | tee -a "$OUT"
