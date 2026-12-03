# frozen_string_literal: true

module Sessions
  # Candidate invite links open the web app, not the API process.
  module InviteLink
    DEFAULT_WEB_BASE = 'http://localhost:5173'

    module_function

    def build(token, env = ENV)
      # Deployed environments must set WEB_BASE_URL. The constant is only a local default.
      base = env['WEB_BASE_URL'].to_s.strip
      base = DEFAULT_WEB_BASE if base.empty?
      "#{base.chomp('/')}/interview/#{token}"
    end
  end
end
