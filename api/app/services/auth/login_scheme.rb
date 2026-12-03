# frozen_string_literal: true

module Auth
  # Picks the tenant scheme written into a login token.
  # A request header wins only when it names a real organization.
  # Otherwise the local demo scheme is used, then the oldest known scheme.
  module LoginScheme
    DEMO_SCHEME = 'test-corp'

    module_function

    def resolve(header:, schemes:)
      list = Array(schemes).map { |scheme| scheme.to_s.strip }.reject(&:empty?)
      requested = header.to_s.strip
      return requested if requested != '' && list.include?(requested)
      return DEMO_SCHEME if list.include?(DEMO_SCHEME)

      list.first || DEMO_SCHEME
    end
  end
end
