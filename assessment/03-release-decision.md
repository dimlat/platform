# 03 — Release decision

Tag: `v1.0.0`
Status: **blocked**
Owner of the open risk: dimlat

## What the gate checked

On this tag the pipeline runs `bash bin/quality-checks.sh` and then `bash bin/release-status.sh`.

The checks cover fit/gap results and field names, stale reports, the invite host, the audio-complete reason, the login tenant, and the web mapping from stored fields to the Required column. The pull-request half of the gate does not run on a tag. It runs when a pull request is opened.

## What it found

The regression checks pass on the fixes in this tree.

`assessment/release-status.txt` is `BLOCKED`. The pipeline is required to fail the tag for that reason even when the checks are green.

## Recommendation

Do not ship `v1.0.0`.

The fixes make the assessor reporting path honest: the invite opens the web app, the required level is visible, an override cannot hide behind a stale report, and a session is not marked fully covered when it is not. That is not the whole product. The candidate interview was not run, so I cannot say the main job works. Background jobs other than fit/gap still execute with tenant scoping turned off.

Shipping would mean telling a client the interview product is ready because the report math is tested. That is the wrong claim.

## If someone ships it anyway

They own the risk that a live interview fails or that a job touches another tenant's row. That owner is dimlat until the status file is changed. Changing the file to `RELEASABLE` without running the interview, or without scoping the remaining jobs, is not a fix. It is deleting the gate.

## What this version does claim

See `RELEASE_NOTES.md`. The claim is limited to the assessor paths listed there, and even those are blocked from release by the unverified interview.
