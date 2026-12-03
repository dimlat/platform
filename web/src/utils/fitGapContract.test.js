import assert from "node:assert/strict";
import test from "node:test";
import { comparisonView, effectiveLevel } from "./fitGapContract.js";

test("required column reads expected_level when required_level was not stored", () => {
  const view = comparisonView({
    skill_label: "React",
    expected_level: 4,
    candidate_level: 2,
    result: "gap",
    delta: -2,
  });

  assert.equal(view.requiredLevel, 4);
  assert.equal(view.isOverride, false);
});

test("required column prefers required_level and flags an override", () => {
  const view = comparisonView({
    required_level: 3,
    expected_level: 3,
    is_override: true,
  });

  assert.equal(view.requiredLevel, 3);
  assert.equal(view.isOverride, true);
});

test("discovered skill level uses the assessor override", () => {
  assert.equal(effectiveLevel(2, 5), 5);
  assert.equal(effectiveLevel(2, null), 2);
});
