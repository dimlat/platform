# frozen_string_literal: true

require 'minitest/autorun'
require_relative '../app/services/fit_gap/compare'

class FitGapCompareTest < Minitest::Test
  Skill = Struct.new(:skill_label, :skill_id, :expected_level)

  def test_match_gap_and_exceed_use_the_override_level
    rows = FitGap::Compare.build(
      vacancy_skills: [
        Skill.new('React', 'SK-ENG-001', 3),
        Skill.new('SQL', 'SK-ENG-004', 4),
        Skill.new('API design', 'SK-ENG-005', 2)
      ],
      portfolio_skills: [
        { skill_id: 'SK-ENG-001', skill_label: 'React', effective_level: 3, confidence: 'high', overridden: false },
        { skill_id: 'SK-ENG-004', skill_label: 'SQL', effective_level: 2, confidence: 'medium', overridden: false },
        { skill_id: 'SK-ENG-005', skill_label: 'API design', effective_level: 4, confidence: 'high', overridden: true }
      ]
    )

    react, sql, api = rows
    assert_equal 'match', react[:result]
    assert_equal 0, react[:delta]
    assert_equal 3, react[:required_level]

    assert_equal 'gap', sql[:result]
    assert_equal(-2, sql[:delta])

    assert_equal 'exceed', api[:result]
    assert_equal 2, api[:delta]
    assert_equal true, api[:is_override]
  end

  def test_duplicate_labels_are_both_kept
    rows = FitGap::Compare.build(
      vacancy_skills: [
        Skill.new('Communication', 'SK-A', 3),
        Skill.new('Communication', 'SK-B', 5)
      ],
      portfolio_skills: [
        { skill_id: 'SK-A', skill_label: 'Communication', effective_level: 3, confidence: 'high', overridden: false },
        { skill_id: 'SK-B', skill_label: 'Communication', effective_level: 2, confidence: 'low', overridden: false }
      ]
    )

    assert_equal 2, rows.length
    assert_equal %w[match gap], rows.map { |row| row[:result] }
    assert_equal [3, 5], rows.map { |row| row[:required_level] }
  end

  def test_missing_skill_is_not_assessed_and_does_not_raise
    rows = FitGap::Compare.build(
      vacancy_skills: [Skill.new('Leadership', 'SK-X', 3), Skill.new('Untyped', nil, nil)],
      portfolio_skills: [
        { skill_id: 'other', skill_label: 'Other', effective_level: 4, confidence: 'high', overridden: false }
      ]
    )

    assert_equal 'not_assessed', rows[0][:result]
    assert_nil rows[0][:candidate_level]
    assert_equal 3, rows[0][:required_level]
    assert_equal 'not_assessed', rows[1][:result]
    assert_nil rows[1][:delta]
  end

  def test_skill_id_match_is_case_insensitive
    rows = FitGap::Compare.build(
      vacancy_skills: [Skill.new('React', 'sk-eng-001', 4)],
      portfolio_skills: [
        { skill_id: 'SK-ENG-001', skill_label: 'Different label', effective_level: 4, confidence: 'high', overridden: false }
      ]
    )

    assert_equal 'match', rows.first[:result]
  end
end
