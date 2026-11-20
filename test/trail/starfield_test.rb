require_relative "trail_helper"

class TrailStarfieldTest < TrailTest
  def field(seed: 7, count: 40, bright_share: 0.5)
    Trail::Starfield.new(width: 120, height: 90, count: count, seed: seed, bright_share: bright_share)
  end

  def rects(svg)
    svg.scan(/<rect x="(\d+)" y="(\d+)" width="(\d+)" height="(\d+)"/).map { |values| values.map(&:to_i) }
  end

  def test_same_seed_draws_the_same_sky
    assert_equal field.to_svg, field.to_svg
    refute_equal field.to_svg, field(seed: 8).to_svg
  end

  def test_every_star_sits_inside_the_tile_on_the_pixel_grid
    rects(field.to_svg).each do |x, y, w, h|
      assert_operator x + w, :<=, 120
      assert_operator y + h, :<=, 90
      assert_equal [0, 0], [x % 2, y % 2]
    end
  end

  def test_draws_at_least_one_pixel_per_star
    assert_equal 40, rects(field(bright_share: 0).to_svg).size
    assert_operator rects(field(bright_share: 1).to_svg).size, :>=, 40
  end

  def test_data_uri_is_a_standalone_svg
    svg = field.to_data_uri.delete_prefix("data:image/svg+xml;base64,").unpack1("m0")

    assert_includes svg, %(xmlns="http://www.w3.org/2000/svg" width="120" height="90")
  end
end
