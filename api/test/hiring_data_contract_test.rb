# frozen_string_literal: true

require 'minitest/autorun'

# Locks the hiring-data defects in the files that actually run.
# These assertions fail on the imported tree and pass once that tree is corrected.
class HiringDataContractTest < Minitest::Test
  ROOT = File.expand_path('../..', __dir__)

  def test_invite_link_opens_the_web_app
    source = read('api/app/models/session.rb')

    assert_includes source, 'InviteLink'
    refute_includes source, 'APP_BASE_URL'
  end

  def test_fit_gap_keeps_every_skill_and_delegates_the_comparison
    source = read('api/app/services/fit_gap/engine.rb')

    refute_includes source, 'index_by(&:skill_label)'
    assert_includes source, 'Compare.build'
  end

  def test_cached_fit_gap_checks_override_freshness
    source = read('api/app/controllers/api/v1/portfolios_controller.rb')

    assert_includes source, 'FitGap::Freshness.stale?'
  end

  def test_audio_complete_does_not_hardcode_all_covered
    source = read('api/app/controllers/api/v1/sessions_controller.rb')

    refute_match(/call\(reason:\s*'all_covered'\)/, source)
    assert_includes source, 'AudioComplete.end_reason'
  end

  def test_login_does_not_pick_an_arbitrary_organization
    source = read('api/app/controllers/api/v1/authentication_controller.rb')

    refute_includes source, 'LIMIT 1'
    assert_includes source, 'Auth::LoginScheme.resolve'
  end

  def test_fit_gap_table_reads_the_stored_level
    source = read('web/src/components/fitgap/ComparisonTable.tsx')

    assert_includes source, 'comparisonView'
  end

  private

  def read(path)
    File.read(File.join(ROOT, path))
  end
end
