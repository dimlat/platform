export function comparisonView(comparison?: {
  required_level?: number | null;
  expected_level?: number | null;
  is_override?: boolean;
  overridden?: boolean;
} | null): {
  requiredLevel: number | null;
  isOverride: boolean;
};

export function effectiveLevel(
  aiLevel: string | number | null | undefined,
  overrideLevel?: number | null
): string | number | null;
