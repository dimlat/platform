#!/usr/bin/env bash
# Runs the regression checks. Does not decide whether a tag may ship.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
ruby="${RUBY:-ruby}"

echo "== API checks =="
"$ruby" "$root/api/test/hiring_data_contract_test.rb"
"$ruby" "$root/api/test/fit_gap_compare_test.rb"
"$ruby" "$root/api/test/fit_gap_freshness_test.rb"
"$ruby" "$root/api/test/invite_link_test.rb"
"$ruby" "$root/api/test/audio_complete_reason_test.rb"
"$ruby" "$root/api/test/login_scheme_test.rb"

echo "== Web checks =="
(cd "$root/web" && npm test)
