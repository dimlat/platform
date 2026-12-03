#!/usr/bin/env bash
# Fails a pull request whose description has no spec, acceptance criteria, or design plan.
set -euo pipefail

body="${PR_BODY:-}"
if [[ -z "$body" || "$body" == "null" ]]; then
  echo "BLOCKED: pull request description is empty."
  echo "Add a spec, acceptance criteria, and a short design plan."
  exit 1
fi

missing=0
for heading in "Spec" "Acceptance criteria" "Design plan"; do
  if ! grep -qi "$heading" <<<"$body"; then
    echo "BLOCKED: description is missing \"${heading}\"."
    missing=1
  fi
done

if [[ "$missing" -ne 0 ]]; then
  exit 1
fi

echo "Definition of ready: present."
