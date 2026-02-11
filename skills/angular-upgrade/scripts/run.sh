#!/usr/bin/env bash
set -euo pipefail

MODE="dry-run"
CI=false
VERBOSE=false

for arg in "$@"; do
  case "$arg" in
    --dry-run) MODE="dry-run" ;;
    --execute) MODE="execute" ;;
    --verify-only) MODE="verify-only" ;;
    --ci) CI=true ;;
    --verbose) VERBOSE=true ;;
    *) echo "Unknown flag: $arg"; exit 2 ;;
  esac
done

log() { echo "[$(date +%H:%M:%S)] $*"; }
vlog() { $VERBOSE && log "$*" || true; }
fail() { echo "ERROR: $*" >&2; exit 1; }

DISCOVER_FILE=".skill-angular-upgrade.discover.txt"
PLAN_FILE=".skill-angular-upgrade.plan.txt"
REPORT_FILE=".skill-angular-upgrade.report.txt"

log "DISCOVER"
{
  echo "Angular upgrade discovery"
  echo "repo: $(pwd)"
  echo "node: $(command -v node >/dev/null && node -v || echo missing)"
  echo "npm: $(command -v npm >/dev/null && npm -v || echo missing)"
  echo "pnpm: $(command -v pnpm >/dev/null && pnpm -v || echo missing)"
  echo "yarn: $(command -v yarn >/dev/null && yarn -v || echo missing)"
  [ -f angular.json ] && echo "angular.json: present" || echo "angular.json: missing"
  [ -f package.json ] && echo "package.json: present" || echo "package.json: missing"
  if [ -f package.json ]; then
    node -e 'const fs=require("fs");const p=JSON.parse(fs.readFileSync("package.json","utf8"));const d={...p.dependencies,...p.devDependencies};for(const k of ["@angular/core","@angular/cli","rxjs","typescript","eslint","@angular-eslint/eslint-plugin"]) if(d[k]) console.log(k+": "+d[k]);' || true
  fi
} | tee "$DISCOVER_FILE"

log "PLAN"
{
  echo "1) Detect package manager and Angular versions"
  echo "2) Propose major-by-major upgrade using ng update"
  echo "3) Compatibility scan: rxjs/typescript/eslint"
  echo "4) Run format/lint/test and summarize"
} | tee "$PLAN_FILE"

if [ "$MODE" = "verify-only" ]; then
  log "VERIFY"
  [ -f package.json ] || fail "No package.json; verify-only not applicable"
  PM="npm"
  [ -f pnpm-lock.yaml ] && PM="pnpm"
  [ -f yarn.lock ] && PM="yarn"
  case "$PM" in
    npm) npm run -s lint || true; npm test -- --watch=false || true ;;
    pnpm) pnpm -s lint || true; pnpm -s test || true ;;
    yarn) yarn -s lint || true; yarn -s test || true ;;
  esac
  log "REPORT"
  echo "verify-only complete" | tee "$REPORT_FILE"
  exit 0
fi

if [ "$MODE" = "execute" ]; then
  log "EXECUTE"
  git diff --quiet || fail "Working tree is dirty. Commit/stash before execute."
  [ -f package.json ] || fail "No package.json; cannot execute"
  PM="npm"
  [ -f pnpm-lock.yaml ] && PM="pnpm"
  [ -f yarn.lock ] && PM="yarn"
  if [ "$PM" = "npm" ]; then
    npx ng update @angular/core @angular/cli --allow-dirty
    npm install
    npm run -s lint || true
    npm test -- --watch=false ${CI:+--browsers=ChromeHeadless} || true
  elif [ "$PM" = "pnpm" ]; then
    pnpm dlx ng update @angular/core @angular/cli --allow-dirty
    pnpm install
    pnpm -s lint || true
    pnpm -s test || true
  else
    yarn ng update @angular/core @angular/cli --allow-dirty
    yarn install
    yarn -s lint || true
    yarn -s test || true
  fi
fi

log "VERIFY"
if [ -f package.json ]; then
  PM="npm"
  [ -f pnpm-lock.yaml ] && PM="pnpm"
  [ -f yarn.lock ] && PM="yarn"
  case "$PM" in
    npm) npm run -s lint || true; npm test -- --watch=false || true ;;
    pnpm) pnpm -s lint || true; pnpm -s test || true ;;
    yarn) yarn -s lint || true; yarn -s test || true ;;
  esac
else
  echo "No Angular workspace found; verification skipped"
fi

log "REPORT"
{
  echo "Mode: $MODE"
  echo "CI: $CI"
  echo "See $DISCOVER_FILE and $PLAN_FILE for upgrade context"
  echo "Rollback: git reset --hard HEAD~1 (if committed) or git checkout -- ."
} | tee "$REPORT_FILE"
