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

OUT=".skill-angular-deps-audit.report.txt"
log "DISCOVER"
[ -f package.json ] || { echo "No package.json; Angular audit not applicable" | tee "$OUT"; exit 0; }
PM="npm"; [ -f pnpm-lock.yaml ] && PM="pnpm"; [ -f yarn.lock ] && PM="yarn"

log "PLAN"
echo "Collect outdated dependencies + security signals + CI impact" | tee "$OUT"

if [ "$MODE" = "execute" ]; then
  log "EXECUTE"
  fail "execute mode intentionally disabled for safety; use dry-run or verify-only"
fi

log "VERIFY"
{
  echo "Package manager: $PM"
  case "$PM" in
    npm)
      npm outdated || true
      npm audit --omit=dev || true
      ;;
    pnpm)
      pnpm outdated || true
      pnpm audit || true
      ;;
    yarn)
      yarn outdated || true
      yarn npm audit || true
      ;;
  esac
  echo "Compatibility scan"
  node -e 'const fs=require("fs");const p=JSON.parse(fs.readFileSync("package.json","utf8"));const d={...p.dependencies,...p.devDependencies};["@angular/core","@angular/cli","rxjs","typescript","eslint","@angular-eslint/eslint-plugin"].forEach(k=>console.log(`${k}: ${d[k]||"not-set"}`));'
  echo "CI files"
  ls -1 .github/workflows 2>/dev/null || true
  [ -f azure-pipelines.yml ] && echo azure-pipelines.yml || true
  [ -f .gitlab-ci.yml ] && echo .gitlab-ci.yml || true
} | tee -a "$OUT"

log "REPORT"
echo "Audit complete. Use report to plan targeted upgrade PRs." | tee -a "$OUT"
