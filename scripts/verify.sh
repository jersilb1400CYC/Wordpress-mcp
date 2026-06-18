#!/usr/bin/env bash
#
# verify.sh — the loop's pass/fail gate.
#
# Returns 0 (PASS) only when every source file is syntactically valid.
# This is the concrete check the agentic loop must run after every change.
# It is intentionally fast and dependency-free so it can run unattended.
#
# What it checks:
#   1. `php -l` on every PHP file outside vendor/ (no fatal parse errors)
#   2. `node --check` on every first-party JS file (app/, labs/)
#
# What it does NOT check (yet): runtime behavior, WordPress integration,
# security correctness. Those are the reviewer subagent's job (see
# .claude/agents/reviewer.md) and a future PHPUnit suite. When you add
# PHPUnit, wire it in below and make it part of the gate.

set -uo pipefail
cd "$(dirname "$0")/.." || exit 2

fail=0

echo "==> PHP lint (excluding vendor/)"
while IFS= read -r -d '' file; do
  if ! out=$(php -l "$file" 2>&1); then
    echo "PHP SYNTAX ERROR: $file"
    echo "$out"
    fail=1
  fi
done < <(find . -name '*.php' -not -path './vendor/*' -print0)

echo "==> JS syntax check (app/, labs/)"
if command -v node >/dev/null 2>&1; then
  while IFS= read -r -d '' file; do
    # skip minified bundles — they are vendored/generated
    case "$file" in
      *.min.js) continue ;;
    esac
    if ! out=$(node --check "$file" 2>&1); then
      echo "JS SYNTAX ERROR: $file"
      echo "$out"
      fail=1
    fi
  done < <(find ./app ./labs -name '*.js' -print0 2>/dev/null)
else
  echo "  node not found — skipping JS check"
fi

echo
if [ "$fail" -eq 0 ]; then
  echo "VERIFY: PASS"
  exit 0
else
  echo "VERIFY: FAIL"
  exit 1
fi
