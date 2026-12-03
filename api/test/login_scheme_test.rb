# frozen_string_literal: true

require 'minitest/autorun'
require_relative '../app/services/auth/login_scheme'

class LoginSchemeTest < Minitest::Test
  def test_does_not_pick_an_arbitrary_first_organization
    scheme = Auth::LoginScheme.resolve(header: nil, schemes: %w[other-corp test-corp])

    assert_equal 'test-corp', scheme
  end

  def test_header_wins_only_when_the_organization_exists
    assert_equal 'acme', Auth::LoginScheme.resolve(header: 'acme', schemes: %w[acme test-corp])
    assert_equal 'acme', Auth::LoginScheme.resolve(header: '  acme  ', schemes: %w[acme test-corp])
    assert_equal 'test-corp', Auth::LoginScheme.resolve(header: 'missing', schemes: %w[test-corp])
    assert_equal 'test-corp', Auth::LoginScheme.resolve(header: '   ', schemes: %w[test-corp])
  end

  def test_falls_back_to_the_oldest_scheme_when_the_demo_scheme_is_absent
    assert_equal 'oldest', Auth::LoginScheme.resolve(header: nil, schemes: %w[oldest newer])
  end
end
