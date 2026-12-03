#!/usr/bin/env bash
# Regression checks. At this commit only the hiring-data contract runs, and it fails.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
ruby="${RUBY:-ruby}"

echo "== API checks =="
"$ruby" "$root/api/test/hiring_data_contract_test.rb"
