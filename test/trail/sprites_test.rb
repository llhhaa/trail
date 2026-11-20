require_relative "trail_helper"

class TrailSpritesTest < TrailTest
  def test_maps_are_rectangular
    Trail::Sprites::ALL.each do |sprite|
      assert_equal [sprite.width], sprite.rows.map(&:length).uniq, sprite.name
    end
  end

  def test_maps_use_only_palette_keys
    allowed = Trail::Sprites::PALETTE.keys + ["."]

    Trail::Sprites::ALL.each do |sprite|
      assert_empty sprite.rows.join.chars.uniq - allowed, sprite.name
    end
  end

  def test_sprites_share_a_height_so_they_stand_on_one_trail
    assert_equal [16], Trail::Sprites::ALL.map(&:height).uniq
  end

  def test_every_phase_status_has_a_sprite
    Trail::Phase::STATUSES.each { |status| assert Trail::Sprites.for(status), status }
  end

  def test_svg_merges_runs_and_skips_transparent_pixels
    sprite = Trail::Sprites::Sprite.new(name: "t", label: "T", rows: ["kk.w", "...."])
    svg = sprite.to_svg(scale: 2)

    assert_includes svg, %(viewBox="0 0 4 2" width="8" height="4")
    assert_includes svg, %(shape-rendering="crispEdges")
    assert_equal [%w[0 0 2], %w[3 0 1]], svg.scan(/<rect x="(\d+)" y="(\d+)" width="(\d+)"/)
  end
end
