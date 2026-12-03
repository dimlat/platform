# 01 — Audit

Time box: one sitting, not the full three to four days. I ranked defects on the paths that decide a hiring outcome: the invite the candidate receives, the session end reason, and the fit/gap numbers an assessor reads. The live microphone interview was not run.

Severity stops at the first match. P0 means the job cannot be done at all. P1 means the screen can look fine while the stored or computed result is wrong, or the job needs a manual workaround. Anything about stored data is at least P1.

## Ship line

Do not put this in front of a client. The reporting defects below are fixed in this tree and covered by checks. The candidate interview itself is still unproven, and most background jobs still run without a tenant set. `assessment/release-status.txt` stays `BLOCKED`.

The repeated pattern: the API and the web app each invented their own field names and their own idea of "done", and nothing compared them. A column, a reason, or a link can be present and still describe a different fact than the one that was stored.

## Ranked findings

### 1. P1 — Invite link opened the API, not the interview. Fixed.

Impact: a candidate who follows the copied link never reaches the interview. An assessor can only work around it by rewriting the host and port by hand.

Evidence: `Session#invite_url` built `APP_BASE_URL + /interview/:token`. The sample config sets that to `http://localhost:3001`, which is the API. The interview route lives on the web app at port 5173. The invite page copies `session.invite_url` straight to the clipboard (`web/src/pages/assessments/AssessmentInvitePage.tsx`).

Class: built wrong. The app has a web origin and an API origin, and the link used the wrong one.

Fix: `Sessions::InviteLink` reads `WEB_BASE_URL` and defaults to `http://localhost:5173`.

### 2. P1 — Fit/gap "Required" column was blank, and overrides were invisible. Fixed.

Impact: an assessor can see Match or Gap and still not see the level the role asked for. A human override changes the candidate level in the calculation and leaves no mark on the row.

Evidence: the engine stored `expected_level` and never set `is_override`. The table rendered `required_level` and `is_override` (`web/src/components/fitgap/ComparisonTable.tsx`, `web/src/types/index.ts`). A stored report of "expected 4, candidate 2, gap" displayed an empty Required cell.

Class: built wrong. Both sides existed. They did not name the same fields.

Fix: the comparison now writes `required_level` and `expected_level` as the same number, and `is_override` when an override supplied the level. The table falls back to `expected_level`, so a report generated before this change still shows the requirement.

### 3. P1 — Two vacancy skills with the same label collapsed into one row. Fixed.

Impact: a role requirement disappears from the hiring report. The count of gaps is then lower than the vacancy.

Evidence: `FitGap::Engine` used `index_by(&:skill_label)` before comparing. The second skill with that label was dropped before any match or gap was computed.

Class: built wrong.

Fix: every vacancy skill becomes a row. Skill ids match case-insensitively before the label is used.

### 4. P1 — A fit/gap report older than an override was served as current. Fixed.

Impact: an assessor changes a level, and the next report can still show the previous hiring result.

Evidence: `PortfoliosController#fitgap` commented that it would return a cached report only when the portfolio had no newer override. The method returned any existing report. The override action destroyed reports on its own path, so the endpoint itself did not enforce the rule.

Class: built wrong. The intended rule was written on the method and not implemented.

Fix: `FitGap::Freshness` treats a report as stale when any `overridden_at` is later than `generated_at`. The endpoint deletes that report and queues another.

### 5. P1 — `audio_complete` stored `all_covered` without checking coverage. Fixed.

Impact: a candidate request can close the session as fully assessed when skills are still uncovered. Downstream confidence and the end reason describe an interview that did not happen.

Evidence: `SessionsController#audio_complete` always called `EndHandler` with `all_covered`. The comment said a coverage re-check had stalled auto-end, so the check was removed and the reason was left as a lie.

Class: built wrong.

Fix: the session still ends, so auto-end is not stalled. The stored reason is `all_covered` only when `Coverage::MapInjector#all_covered?` is true. Otherwise it is `manual_candidate`.

### 6. P1 — Login could stamp the token with an arbitrary tenant. Fixed.

Impact: an admin who signs in can be scoped to the wrong organization, and then read or write that tenant's assessments.

Evidence: `AuthenticationController#resolve_scheme` used `SELECT scheme FROM organizations LIMIT 1` with no order when the tenant header was absent.

Class: built wrong.

Fix: `Auth::LoginScheme` uses the header only when that scheme exists. Otherwise it uses `test-corp`, then the oldest scheme.

### 7. P1 — The login form had no user to sign in with. Fixed.

Impact: the sign-in screen always fails until someone creates a user in a console. The product's own seed did not create one.

Evidence: `db/seeds.rb` created an organization and skills, then told you to mint a JWT. `User` is required by `POST /api/v1/auth/login`, and the role must be `admin`.

Class: missing setup, not a wrong formula. It still blocks the front door.

Fix: seed creates `admin@example.com` / `password1234` with role `admin`. Local demo credential only.

### 8. P2 — The hiring recommendation was hidden once a culture paragraph existed. Fixed.

Impact: the overall recommendation is stored and printed in the PDF, and the screen showed only the culture paragraph (`culture_narrative || overall_narrative`).

Class: built wrong. Data was correct and not shown.

Fix: the fit/gap page shows the culture paragraph and the hiring recommendation as separate blocks. Discovered skills on that page use the override level when one exists.

### 9. P2 — Create and update claimed the system prompt was already generated. Fixed.

Impact: the response said `system_prompt_generated: true` at the moment the job was only queued. Create also returned the raw record instead of the skill payload used by show and update.

Class: built wrong.

Fix: both responses use the skill payload and `system_prompt_generated: false` with `system_prompt_status: "queued"`.

## Left open

| Item | Severity | Why it is still open |
|---|---|---|
| Live interview (microphone, websocket, model) | Unverified, treat as blocking the release | Not executed. No Gemini session was run. |
| `TenantScoped` returns every row when `Current.tenant_id` is unset | P2 | Fit/gap generation now sets the tenant from the portfolio's session. Other jobs still load by primary key with the scope open. |
| Tenant middleware decodes the bearer token without checking the signature | P2 | Assessor routes verify that same token before they run. I did not change the middleware without a request-level test. |
| Cosmetic and copy issues, camera check, speed test | P3 | Not this pass. |

## What I did not have a spec for

There is no acceptance criterion in this repo for invite-link host, fit/gap field names, or when `all_covered` may be stored. I treated the web types and the controller comments as the spec those features were already claiming, and I wrote that assumption here. Where the web type and the API disagreed, I called it built wrong, not unspecified.
