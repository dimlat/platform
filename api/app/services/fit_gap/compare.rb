# frozen_string_literal: true

module FitGap
  # Turns vacancy requirements and portfolio skills into the comparison rows
  # the report stores and the web app renders.
  #
  # The web table reads `required_level` and `is_override`. Older payloads
  # only had `expected_level`, so both names are written.
  module Compare
    module_function

    def build(vacancy_skills:, portfolio_skills:)
      Array(vacancy_skills).map do |vacancy_skill|
        label = vacancy_skill.skill_label
        skill_id = vacancy_skill.skill_id
        expected = vacancy_skill.expected_level
        portfolio_skill = find_portfolio_skill(portfolio_skills, label, skill_id)
        candidate = portfolio_skill && portfolio_skill[:effective_level]

        if !candidate.nil? && !expected.nil?
          candidate_level = candidate.to_i
          expected_level = expected.to_i
          delta = candidate_level - expected_level
          result = if delta.zero?
                     'match'
                   elsif delta.positive?
                     'exceed'
                   else
                     'gap'
                   end
        else
          candidate_level = nil
          expected_level = expected
          delta = nil
          result = 'not_assessed'
        end

        {
          skill_label: label,
          skill_id: skill_id,
          candidate_level: candidate_level,
          expected_level: expected_level,
          required_level: expected_level,
          result: result,
          delta: delta,
          confidence: portfolio_skill && portfolio_skill[:confidence],
          is_override: portfolio_skill ? portfolio_skill[:overridden] == true : false
        }
      end
    end

    def find_portfolio_skill(portfolio_skills, label, skill_id)
      list = Array(portfolio_skills)
      if !skill_id.nil? && skill_id.to_s != ''
        found = list.find { |skill| skill[:skill_id].to_s.casecmp?(skill_id.to_s) }
        return found if found
      end

      return nil if label.nil?

      list.find { |skill| skill[:skill_label].to_s.casecmp?(label.to_s) }
    end
  end
end
