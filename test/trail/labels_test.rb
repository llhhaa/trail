require_relative 'trail_helper'

class TrailLabelsTest < TrailTest
  def test_every_label_has_copy_for_every_skin
    skins = Trail::Skin::ALL.map(&:name)

    Trail::Labels::COPY.each { |key, copy| assert_equal skins, copy.keys, key }
  end

  def test_covers_every_group_and_route
    (Trail::Track::STATUSES + Trail::Track::ROUTES).each { |key| assert Trail::Labels.for(key), key }
  end

  def test_looks_up_by_string_or_symbol
    assert_equal({ 'pioneer' => 'Camped', 'guide' => 'Parked' }, Trail::Labels.for('parked'))
    assert_equal Trail::Labels.for('side'), Trail::Labels.for(:side)
  end

  def test_unknown_key_raises
    assert_raises(KeyError) { Trail::Labels.for(:nope) }
  end
end
