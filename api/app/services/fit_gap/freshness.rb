# frozen_string_literal: true

module FitGap
  # A stored fit/gap report is stale once an assessor override is newer than it.
  module Freshness
    module_function

    def stale?(generated_at:, override_ats:)
      latest = Array(override_ats).compact.max
      return false if latest.nil?
      return true if generated_at.nil?

      latest > generated_at
    end
  end
end
