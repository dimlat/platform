# 01 — Audit

Time box: one sitting, not the full three to four days. These notes were written before the code changes. Status below is the state of the imported tree.

Severity stops at the first match. P0 means the job cannot be done at all. P1 means the screen can look fine while the stored or computed result is wrong, or the job needs a manual workaround. Anything about stored data is at least P1.

## Ship line

Do not put this in front of a client. The pattern under the P1s: the API and the web app each named the facts differently, and nothing compared them. A link, a column, or an end reason can be present and still describe a different fact than the one that was stored.

## Ranked findings

### 1. P1 — Invite link opens the API, not the interview. Open.

Impact: a candidate who follows the copied link never reaches the interview. An assessor can only work around it by rewriting the host and port by hand.

Evidence: `Session#invite_url` builds `APP_BASE_URL + /interview/:token`. The sample config sets that to `http://localhost:3001`, which is the API. The interview route lives on the web app at port 5173. The invite page copies `session.invite_url` straight to the clipboard (`web/src/pages/assessments/AssessmentInvitePage.tsx`).

Class: built wrong. The app has a web origin and an API origin, and the link uses the wrong one.

### 2. P1 — Fit/gap "Required" column is blank, and overrides are invisible. Open.

Impact: an assessor can see Match or Gap and still not see the level the role asked for. A human override changes the candidate level in the calculation and leaves no mark on the row.

Evidence: the engine stores `expected_level` and never sets `is_override`. The table renders `required_level` and `is_override` (`web/src/components/fitgap/ComparisonTable.tsx`, `web/src/types/index.ts`). A stored report of "expected 4, candidate 2, gap" displays an empty Required cell.

Class: built wrong. Both sides exist. They do not name the same fields.

### 3. P1 — Two vacancy skills with the same label collapse into one row. Open.

Impact: a role requirement disappears from the hiring report. The count of gaps is then lower than the vacancy.

Evidence: `FitGap::Engine` uses `index_by(&:skill_label)` before comparing. The second skill with that label is dropped before any match or gap is computed.

Class: built wrong.

### 4. P1 — A fit/gap report older than an override is served as current. Open.

Impact: an assessor changes a level, and the next report can still show the previous hiring result.

Evidence: `PortfoliosController#fitgap` comments that it returns a cached report only when the portfolio has no newer override. The method returns any existing report. The override action destroys reports on its own path, so the endpoint itself does not enforce the rule.

Class: built wrong. The intended rule is written on the method and not implemented.

### 5. P1 — `audio_complete` stores `all_covered` without checking coverage. Open.

Impact: a candidate request can close the session as fully assessed when skills are still uncovered. Downstream confidence and the end reason describe an interview that did not happen.

Evidence: `SessionsController#audio_complete` always calls `EndHandler` with `all_covered`. The comment says a coverage re-check had stalled auto-end, so the check was removed and the reason was left as a lie.

Class: built wrong.

### 6. P1 — Login can stamp the token with an arbitrary tenant. Open.

Impact: an admin who signs in can be scoped to the wrong organization, and then read or write that tenant's assessments.

Evidence: `AuthenticationController#resolve_scheme` uses `SELECT scheme FROM organizations LIMIT 1` with no order when the tenant header is absent.

Class: built wrong.

### 7. P1 — The login form has no user to sign in with. Open.

Impact: the sign-in screen always fails until someone creates a user in a console. The product's own seed does not create one.

Evidence: `db/seeds.rb` creates an organization and skills, then tells you to mint a JWT. `User` is required by `POST /api/v1/auth/login`, and the role must be `admin`.

Class: missing setup, not a wrong formula. It still blocks the front door.

### 8. P2 — The hiring recommendation is hidden once a culture paragraph exists. Open.

Impact: the overall recommendation is stored and printed in the PDF, and the screen shows only the culture paragraph (`culture_narrative || overall_narrative`).

Class: built wrong. Data is correct and not shown.

### 9. P2 — Create and update claim the system prompt is already generated. Open.

Impact: the response says `system_prompt_generated: true` at the moment the job is only queued. Create also returns the raw record instead of the skill payload used by show and update.

Class: built wrong.

## Left open on purpose for this pass

| Item | Severity | Why it stays open |
|---|---|---|
| Live interview (microphone, websocket, model) | Unverified | Not executed. No Gemini session was run. |
| `TenantScoped` returns every row when `Current.tenant_id` is unset | P2 | Jobs load by primary key with the scope open. |
| Tenant middleware decodes the bearer token without checking the signature | P2 | Assessor routes verify that same token before they run. |
| Cosmetic and copy issues, camera check, speed test | P3 | Not this pass. |

## What was not specified in this repo

There is no acceptance criterion in this repo for invite-link host, fit/gap field names, or when `all_covered` may be stored. I treated the web types and the controller comments as the spec those features were already claiming. Where the web type and the API disagreed, I called it built wrong, not unspecified.
