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

  def test_pioneer_sprites_paint_fixed_fills_and_name_their_skin
    svg = Trail::Sprites::WAGON.to_svg

    assert_includes svg, %(<svg class="sprite sprite--wagon" data-skin="pioneer")
    assert_includes svg, %(fill="#2b1d14")
    refute_includes svg, %(class="px-)
  end

  def test_lanterns_are_rectangular_and_use_only_guide_palette_keys
    allowed = Trail::Sprites::GUIDE_PALETTE.keys + ["."]

    Trail::Sprites::LANTERNS.each do |sprite|
      assert_equal [sprite.width], sprite.rows.map(&:length).uniq, sprite.name
      assert_empty sprite.rows.join.chars.uniq - allowed, sprite.name
    end
  end

  def test_lanterns_paint_with_theme_classes_not_fills
    Trail::Sprites::LANTERNS.each do |sprite|
      svg = sprite.to_svg

      assert_includes svg, %(<svg class="sprite sprite--#{sprite.name}" data-skin="guide")
      assert_includes svg, %(class="px-ink")
      refute_includes svg, %(fill="#)
    end
  end

  def test_every_theme_has_a_current_color_icon_without_a_skin
    assert_equal Trail::Skin::THEMES.sort, Trail::Sprites::THEME_ICONS.keys.sort
    Trail::Sprites::THEME_ICONS.each do |theme, icon|
      svg = icon.to_svg

      assert_equal [10], icon.rows.map(&:length).uniq, theme
      assert_equal 10, icon.height, theme
      assert_includes svg, %(fill="currentColor"), theme
      refute_includes svg, 'data-skin', theme
    end
  end

  def test_lit_lantern_has_glass_and_a_flame_and_unlit_lantern_is_line_art
    assert_equal %w[f k l], Trail::Sprites::LANTERN_LIT.rows.join.delete(".").chars.uniq.sort
    assert_equal %w[k], Trail::Sprites::LANTERN_UNLIT.rows.join.delete(".").chars.uniq
    assert_equal ["Lantern: in progress", "Lantern: resume here"], Trail::Sprites::LANTERNS.map(&:label)
  end
end
