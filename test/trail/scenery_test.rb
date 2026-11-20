require_relative "trail_helper"

class TrailSceneryTest < TrailTest
  def test_tiles_are_rectangular_and_use_palette_keys
    allowed = Trail::Sprites::PALETTE.keys + ["."]

    Trail::Scenery::ALL.each do |sprite|
      assert_equal [sprite.width], sprite.rows.map(&:length).uniq, sprite.name
      assert_empty sprite.rows.join.chars.uniq - allowed, sprite.name
    end
  end

  def test_ground_tiles_fill_their_bottom_row_so_they_repeat_without_gaps
    [Trail::Scenery::HILLS, Trail::Scenery::PRAIRIE].each do |sprite|
      refute_includes sprite.rows.last, ".", sprite.name
    end
  end

  def test_data_uri_is_a_standalone_svg_at_scale
    uri = Trail::Sprites::Sprite.new(name: "t", label: "T", rows: ["k.", ".k"]).to_data_uri(scale: 3)
    svg = uri.delete_prefix("data:image/svg+xml;base64,").unpack1("m0")

    assert_includes svg, %(xmlns="http://www.w3.org/2000/svg")
    assert_includes svg, %(width="6" height="6")
    refute_includes svg, "aria-label"
  end

  def test_renderer_defines_a_custom_property_per_tile
    html = Trail::Renderer.new.call(Trail::Board.new)

    %w[moon hills prairie].each { |name| assert_includes html, "--scenery-#{name}: url(\"data:image/svg+xml;base64," }
  end
end
