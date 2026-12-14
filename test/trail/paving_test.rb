require_relative 'trail_helper'

class TrailPavingTest < TrailTest
  def test_pattern_tiles_at_the_pavings_scale
    pattern = Trail::Paving::DIRT.to_pattern

    assert pattern.start_with?(%(<pattern id="paving-pioneer" patternUnits="userSpaceOnUse" viewBox="0 0 20 1" width="80" height="4">))
    assert_includes pattern, %(<rect x="0" y="0" width="4" height="1" fill="#5b4630"/>)
    assert pattern.end_with?('</pattern>')
  end

  def test_cobbles_are_two_courses_of_staggered_stones
    cobbles = Trail::Paving::COBBLES

    assert_equal [16, 12], [cobbles.width, cobbles.height]
    assert_includes cobbles.to_pattern, %(id="paving-guide")
    assert_equal ['pave-cobble'], cobbles.to_pattern.scan(/class="([\w-]+)"/).flatten.uniq
  end

  def test_every_row_is_as_wide_as_the_first
    [Trail::Paving::COBBLES, Trail::Paving::DIRT].each do |paving|
      assert_equal [paving.width], paving.rows.map(&:length).uniq, paving.name
    end
  end
end
