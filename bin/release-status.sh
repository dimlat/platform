#!/usr/bin/env bash
# Prints RELEASABLE or BLOCKED from assessment/release-status.txt.
# Exits 1 when the version is blocked, so a tag pipeline cannot go green by accident.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
file="$root/assessment/release-status.txt"

if [[ ! -f "$file" ]]; then
  echo "BLOCKED: assessment/release-status.txt is missing."
  exit 1
fi

status="$(head -n 1 "$file" | tr -d '[:space:]')"
echo "$status"
tail -n +2 "$file"

if [[ "$status" != "RELEASABLE" ]]; then
  exit 1
fi
