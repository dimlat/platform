# 02 — Quality system

## What it is

Two gates, both small.

1. A pull request cannot pass unless the description contains a spec, acceptance criteria, and a design plan, and the diff includes a test when `api/app/` or `web/src/` changes.
2. Regression checks lock the data defects from the audit: fit/gap arithmetic and field names, stale reports, the invite host, the audio-complete reason, and the login tenant.

The release tag reads `assessment/release-status.txt`. Tests can pass and the tag can still be **blocked**. That is deliberate. A green unit run is not a decision to ship.

## How to run it

From the repo root:

```bash
bash bin/quality-checks.sh
bash bin/release-status.sh
```

`quality-checks.sh` runs the Ruby files under `api/test/` and `npm test` in `web/`. It needs Ruby and Node. It does not need Postgres, Redis, or a Gemini key.

`release-status.sh` exits 1 while the first line of `assessment/release-status.txt` is not `RELEASABLE`.

GitHub Actions (`.github/workflows/quality.yml`) runs the same checks on pull requests and on pushes to `main`. On a tag named `v*`, it also publishes the release status into the job summary and fails the workflow when the status is blocked.

The pull request template is `.github/pull_request_template.md`.

## What each check protects

| Check | Protects | Does not protect |
|---|---|---|
| `api/test/hiring_data_contract_test.rb` | The files that ship still contain the corrected invite, comparison, freshness, end reason, login scheme, and table mapping | Behavior of code that is not named in those files |
| `api/test/fit_gap_compare_test.rb` | Match, gap, exceed, missing skills, duplicate labels, `required_level`, `is_override` | The Gemini narrative text |
| `api/test/fit_gap_freshness_test.rb` | A report older than an override is stale | The Sidekiq job actually running |
| `api/test/invite_link_test.rb` | Invite links use `WEB_BASE_URL`, not port 3001 | That the web server is up |
| `api/test/audio_complete_reason_test.rb` | Incomplete coverage is not stored as `all_covered` | The websocket path that also ends sessions |
| `api/test/login_scheme_test.rb` | Login does not pick an arbitrary organization | Password hashing and the users table |
| `web/src/utils/fitGapContract.test.js` | The screen reads `expected_level` when `required_level` is absent, and an override replaces the shown level | A browser click-through |
| Definition-of-ready script | A pull request with no spec, acceptance criteria, or design plan | The quality of the spec itself |
| Test-presence script | A code change with no test file in the same diff | Whether the test asserts something real |
| `release-status.txt` | The tag cannot go green while the written decision is blocked | A substitute for the checks above |

## Red to green

`68ad561` adds `api/test/hiring_data_contract_test.rb` while the imported code is still in place. `ruby api/test/hiring_data_contract_test.rb` exits 1: 6 runs, 6 failures. The failures are the invite host, the collapsed fit/gap rows, the cache that ignores overrides, the hardcoded `all_covered` reason, `LIMIT 1` on login, and the table reading only `required_level`.

`c01ab93` changes those files and adds the behavior checks. The same contract test exits 0 (6 runs, 0 failures), and `bash bin/quality-checks.sh` exits 0. No assertion from `68ad561` was deleted or weakened.

## What I chose not to automate

A full Rails request spec and a browser pass need Postgres, Redis, and a running web app. They would be the right next checks. They were out of this pass. The pure checks above fail on the same class of mistake without that setup.
