/** Fields the fit/gap table needs, accepting both the current and the old API shape. */
export function comparisonView(comparison) {
  const source = comparison ?? {};
  const required = source.required_level ?? source.expected_level;
  return {
    requiredLevel: required == null ? null : required,
    isOverride: Boolean(source.is_override || source.overridden),
  };
}

/** Assessor override wins over the model level on the report page. */
export function effectiveLevel(aiLevel, overrideLevel) {
  if (overrideLevel != null) return overrideLevel;
  return aiLevel ?? null;
}
