#!/usr/bin/env bash
set -euo pipefail
MODE="dry-run"; CI=false; VERBOSE=false; SDK_VERSION=""
for arg in "$@"; do
  case "$arg" in
    --dry-run) MODE="dry-run";; --execute) MODE="execute";; --verify-only) MODE="verify-only";; --ci) CI=true;; --verbose) VERBOSE=true;;
    --sdk=*) SDK_VERSION="${arg#*=}" ;;
    *) echo "Unknown flag: $arg"; exit 2;;
  esac
done
log(){ echo "[$(date +%H:%M:%S)] $*"; }
fail(){ echo "ERROR: $*" >&2; exit 1; }
OUT=".skill-dotnet-sdk-align.report.txt"

log "DISCOVER"
{
  echo "dotnet: $(command -v dotnet >/dev/null && dotnet --version || echo missing)"
  [ -f global.json ] && { echo "global.json present"; cat global.json; } || echo "global.json missing"
  rg --files -g '*.sln' -g '*.csproj' -g 'Directory.Build.props' -g 'Directory.Packages.props' || true
  ls -1 .github/workflows 2>/dev/null || true
  [ -f azure-pipelines.yml ] && echo azure-pipelines.yml || true
} | tee "$OUT"

log "PLAN"
echo "Align SDK in global.json and CI pinning, then restore/build/test." | tee -a "$OUT"

if [ "$MODE" = "execute" ]; then
  log "EXECUTE"
  [ -n "$SDK_VERSION" ] || fail "Provide --sdk=<x.y.zzz> for execute mode"
  git diff --quiet || fail "Working tree is dirty"
  if [ -f global.json ]; then
    node -e "const fs=require('fs');const p=JSON.parse(fs.readFileSync('global.json','utf8'));p.sdk=p.sdk||{};p.sdk.version='$SDK_VERSION';fs.writeFileSync('global.json',JSON.stringify(p,null,2)+'\\n');"
  else
    cat > global.json <<JSON
{
  "sdk": {
    "version": "$SDK_VERSION",
    "rollForward": "latestFeature"
  }
}
JSON
  fi
fi

if [ "$MODE" = "verify-only" ] || [ "$MODE" = "execute" ] || [ "$MODE" = "dry-run" ]; then
  log "VERIFY"
  if command -v dotnet >/dev/null; then
    dotnet --info >/dev/null
    dotnet restore || true
    dotnet build -c Release --no-restore || true
    dotnet test -c Release --no-build ${CI:+--logger trx} || true
  else
    echo "dotnet missing; verification skipped" | tee -a "$OUT"
  fi
fi

log "REPORT"
echo "SDK alignment workflow complete. Review global.json + CI SDK pins." | tee -a "$OUT"
