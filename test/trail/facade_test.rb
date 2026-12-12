require_relative 'trail_helper'

class TrailFacadeTest < TrailTest
  def test_buildings_span_the_strip_and_fit_under_its_height
    buildings = Trail::Facade::BUILDINGS

    assert_equal 0, buildings.first.x
    assert_equal Trail::Facade::WIDTH, buildings.sum(&:width)
    buildings.each_cons(2) { |a, b| assert_equal a.x + a.width, b.x }
    assert(buildings.all? { |building| building.height <= Trail::Facade::HEIGHT })
  end

  def test_a_few_windows_are_lit_and_each_exists
    lit = Trail::Facade::SVG.scan('facade-window--lit').size

    assert_includes 3..5, lit
    assert_equal Trail::Facade::LIT.values.sum(&:size), lit
    Trail::Facade::LIT.each do |index, cells|
      cells.each { |cell| assert_includes Trail::Facade::BUILDINGS.fetch(index).windows, cell }
    end
  end

  def test_svg_is_decorative_crisp_and_flat
    svg = Trail::Facade::SVG

    assert svg.start_with?(%(<svg class="facade" data-skin="guide" viewBox="0 0 960 64"))
    assert_includes svg, %(shape-rendering="crispEdges" aria-hidden="true")
    assert_includes svg, %(<pattern id="facade-hatch")
    refute_match(/gradient|<text/i, svg)
  end
end
