# v1.0.0

This version claims to deliver a local assessor flow that:

- creates an assessment and a vacancy
- issues a candidate invite link that opens the web app
- ends a session with an end reason that matches coverage
- shows a fit/gap report whose required level, result, and override flag match the stored comparison
- refuses to serve a fit/gap report that is older than an assessor override
- signs a local admin in against the demo tenant, not an arbitrary organization

It does not claim that a live interview has been run, or that every background job is tenant-scoped.

The release status for this tag is **blocked**. See `assessment/03-release-decision.md`.
