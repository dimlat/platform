# frozen_string_literal: true

require 'minitest/autorun'
require_relative '../app/services/fit_gap/freshness'

class FitGapFreshnessTest < Minitest::Test
  def test_report_older_than_an_override_is_stale
    generated = Time.utc(2026, 12, 3, 10, 0, 0)
    override = Time.utc(2026, 12, 3, 10, 5, 0)

    assert FitGap::Freshness.stale?(generated_at: generated, override_ats: [override])
  end

  def test_report_newer_than_overrides_can_be_served
    generated = Time.utc(2026, 12, 3, 11, 0, 0)
    override = Time.utc(2026, 12, 3, 10, 5, 0)

    refute FitGap::Freshness.stale?(generated_at: generated, override_ats: [override, nil])
  end

  def test_no_overrides_is_not_stale
    refute FitGap::Freshness.stale?(generated_at: Time.utc(2026, 12, 3, 11, 0, 0), override_ats: [])
  end
end
