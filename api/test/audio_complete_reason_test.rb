# frozen_string_literal: true

require 'minitest/autorun'
require_relative '../app/services/sessions/audio_complete'

class AudioCompleteReasonTest < Minitest::Test
  def test_incomplete_coverage_is_not_stored_as_fully_covered
    assert_equal 'manual_candidate', Sessions::AudioComplete.end_reason(all_covered: false)
  end

  def test_complete_coverage_keeps_the_all_covered_reason
    assert_equal 'all_covered', Sessions::AudioComplete.end_reason(all_covered: true)
  end
end
