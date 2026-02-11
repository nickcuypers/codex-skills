#!/usr/bin/env bash
set -euo pipefail
MODE="dry-run"; CI=false; VERBOSE=false; FEATURE=""
for arg in "$@"; do
  case "$arg" in
    --dry-run) MODE="dry-run";;
    --execute) MODE="execute";;
    --verify-only) MODE="verify-only";;
    --ci) CI=true;;
    --verbose) VERBOSE=true;;
    --feature=*) FEATURE="${arg#*=}";;
    *) echo "Unknown flag: $arg"; exit 2;;
  esac
done
log(){ echo "[$(date +%H:%M:%S)] $*"; }
fail(){ echo "ERROR: $*" >&2; exit 1; }
OUT=".skill-flutter-feature-bootstrap.report.txt"
BASE="lib/features"

log "DISCOVER"
{
  [ -f pubspec.yaml ] && echo "pubspec.yaml present" || echo "pubspec.yaml missing"
  echo "feature: ${FEATURE:-unset}"
  [ -d "$BASE" ] && echo "$BASE present" || echo "$BASE missing (will create in execute mode)"
} | tee "$OUT"

log "PLAN"
echo "Scaffold feature folders + starter files + test stubs" | tee -a "$OUT"

if [ "$MODE" = "verify-only" ]; then
  [ -n "$FEATURE" ] || fail "--feature=<name> required"
  echo "Would verify structure for feature '$FEATURE'" | tee -a "$OUT"
  exit 0
fi

if [ "$MODE" = "execute" ]; then
  log "EXECUTE"
  [ -n "$FEATURE" ] || fail "--feature=<name> required"
  git diff --quiet || fail "Working tree is dirty"
  mkdir -p "$BASE/$FEATURE"/{presentation,application,domain,data}
  cat > "$BASE/$FEATURE/presentation/${FEATURE}_screen.dart" <<DART
import 'package:flutter/widgets.dart';

class ${FEATURE^}Screen extends StatelessWidget {
  const ${FEATURE^}Screen({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
DART
  mkdir -p test/features/$FEATURE
  cat > "test/features/$FEATURE/${FEATURE}_screen_test.dart" <<DART
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('placeholder', () {
    expect(true, isTrue);
  });
}
DART
fi

log "VERIFY"
if [ -n "$FEATURE" ] && [ -d "$BASE/$FEATURE" ]; then
  find "$BASE/$FEATURE" -maxdepth 2 -type d | tee -a "$OUT"
else
  echo "No scaffolded feature to verify" | tee -a "$OUT"
fi

log "REPORT"
echo "Feature bootstrap workflow complete" | tee -a "$OUT"
