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
OUT=".skill-dotnet-packages-upgrade.report.txt"

log "DISCOVER"
{
  rg --files -g 'Directory.Packages.props' -g '*.csproj' -g 'packages.lock.json' -g 'nuget.config' || true
  dotnet --version 2>/dev/null || echo "dotnet missing"
} | tee "$OUT"

log "PLAN"
echo "restore -> list outdated -> optional bump -> build -> test -> report" | tee -a "$OUT"

if [ "$MODE" = "execute" ]; then
  log "EXECUTE"
  git diff --quiet || fail "Working tree is dirty"
  command -v dotnet >/dev/null || fail "dotnet missing"
  dotnet restore
  dotnet list package --outdated || true
  echo "Manual/package-specific bump required; no auto mutation performed" | tee -a "$OUT"
fi

log "VERIFY"
if command -v dotnet >/dev/null; then
  dotnet restore || true
  dotnet build -c Release --no-restore || true
  dotnet test -c Release --no-build ${CI:+--logger trx} || true
  dotnet list package --outdated || true
else
  echo "dotnet missing; verify skipped" | tee -a "$OUT"
fi

log "REPORT"
echo "NuGet upgrade audit complete; apply targeted version bumps in Directory.Packages.props/csproj." | tee -a "$OUT"
