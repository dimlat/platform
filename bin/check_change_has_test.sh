#!/usr/bin/env bash
# Fails when application code changes and the same diff has no test.
set -euo pipefail

base="${1:-origin/main}"
if git rev-parse --verify "${base}" >/dev/null 2>&1; then
  files="$(git diff --name-only "${base}...HEAD" || git diff --name-only "${base}" HEAD)"
else
  files="$(git diff --name-only HEAD~1 HEAD 2>/dev/null || true)"
fi

code="$(printf '%s\n' "$files" | grep -E '^(api/app/|web/src/)' | grep -vE '(^api/test/|\.test\.js$)' || true)"
tests="$(printf '%s\n' "$files" | grep -E '(^api/test/|\.test\.js$)' || true)"

if [[ -n "$code" && -z "$tests" ]]; then
  echo "BLOCKED: application code changed without a test."
  printf '%s\n' "$code"
  exit 1
fi

echo "Test presence: ok."
