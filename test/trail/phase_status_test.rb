require_relative 'trail_helper'

class TrailPhaseStatusTest < TrailTest
  def test_every_phase_status_presents
    expected = {
      'todo' => ['phase--todo', nil, %w[signpost]],
      'active' => ['phase--active', 'NOW', %w[wagon lantern-lit]],
      'blocked' => ['phase--blocked', 'BLOCKED', %w[river]],
      'done' => ['phase--done', 'Done', %w[flag]],
      'skipped' => ['phase--skipped', 'Skipped', %w[tracks]]
    }
    presented = Trail::Phase::STATUSES.to_h do |status|
      phase_status = Trail::PhaseStatus.for(status)
      [status, [phase_status.modifier, phase_status.word, phase_status.sprites.map(&:name)]]
    end

    assert_equal expected, presented
  end

  def test_unknown_status_raises
    assert_raises(Trail::Error) { Trail::PhaseStatus.for('lost') }
  end
end
