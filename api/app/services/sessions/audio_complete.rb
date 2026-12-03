# frozen_string_literal: true

module Sessions
  # The HTTP audio-complete call always ends the session.
  # `all_covered` is reserved for a session whose coverage map is actually complete.
  module AudioComplete
    module_function

    def end_reason(all_covered:)
      all_covered ? 'all_covered' : 'manual_candidate'
    end
  end
end
