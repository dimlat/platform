# frozen_string_literal: true

require 'minitest/autorun'
require_relative '../app/services/sessions/invite_link'

class InviteLinkTest < Minitest::Test
  def test_link_opens_the_web_app_not_the_api_port
    link = Sessions::InviteLink.build('abc123', {})

    assert_equal 'http://localhost:5173/interview/abc123', link
    refute_includes link, ':3001'
  end

  def test_web_base_url_is_used_and_trailing_slash_is_stripped
    env = { 'WEB_BASE_URL' => 'https://interviews.example.com/' }

    assert_equal(
      'https://interviews.example.com/interview/abc123',
      Sessions::InviteLink.build('abc123', env)
    )
  end
end
