#!/usr/bin/env bash
# Advisory pre-PR checks for abhirupghosh/leomarchy (migrated from retired GitHub Actions CI).
# Usage: ./scripts/pre-pr-check.sh [--advisory]
set -uo pipefail

ADVISORY=0
if [[ "${1:-}" == "--advisory" ]]; then ADVISORY=1; fi

ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$ROOT"

PASS=0
FAIL=0
RESULTS=()

run_check() {
  local name="$1"
  local cmd="$2"
  echo "=== [pre-pr] $name ==="
  if bash -eo pipefail -c "$cmd"; then
    PASS=$((PASS + 1))
    RESULTS+=("PASS: $name")
  else
    FAIL=$((FAIL + 1))
    RESULTS+=("FAIL: $name")
  fi
}

run_check "i18n structural test" 'I18N_STRUCTURAL=1 bash test/shell.d/i18n-test.sh'
run_check "i18n extract-scan check" 'python3 scripts/i18n-sync.py extract-scan --check'

echo ""
echo "=== Pre-PR Advisory Summary ($PASS passed, $FAIL failed) ==="
for r in "${RESULTS[@]}"; do echo "  $r"; done
if [[ "$FAIL" -gt 0 && "$ADVISORY" -eq 0 ]]; then exit 1; fi
exit 0
