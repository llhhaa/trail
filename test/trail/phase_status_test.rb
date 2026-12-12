require_relative 'trail_helper'

class TrailPhaseStatusTest < TrailTest
  def test_every_phase_status_presents
    expected = {
      'todo' => ['phase--todo', nil, 'signpost'],
      'active' => %w[phase--active NOW wagon],
      'blocked' => %w[phase--blocked BLOCKED river],
      'done' => %w[phase--done Done flag],
      'skipped' => %w[phase--skipped Skipped tracks]
    }
    presented = Trail::Phase::STATUSES.to_h do |status|
      phase_status = Trail::PhaseStatus.for(status)
      [status, [phase_status.modifier, phase_status.word, phase_status.sprite.name]]
    end

    assert_equal expected, presented
  end

  def test_unknown_status_raises
    assert_raises(Trail::Error) { Trail::PhaseStatus.for('lost') }
  end
end
