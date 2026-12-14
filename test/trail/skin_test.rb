require_relative 'trail_helper'

class TrailSkinTest < TrailTest
  def test_themes_are_night_paper_pioneer_with_night_as_default
    assert_equal %w[night paper pioneer], Trail::Skin::THEMES
    assert_equal Trail::Skin::ALL.flat_map(&:themes).sort, Trail::Skin::THEMES.sort
    assert_includes Trail::Skin::THEMES, Trail::Skin::DEFAULT_THEME
    assert_equal 'night', Trail::Skin::DEFAULT_THEME
  end

  def test_each_theme_belongs_to_one_skin
    assert_equal Trail::Skin::THEMES.uniq, Trail::Skin::THEMES
    assert_equal %w[pioneer], Trail::Skin::PIONEER.themes
    assert_equal %w[night paper], Trail::Skin::GUIDE.themes
  end

  def test_pioneer_owns_the_frontier_and_its_scenery
    assert_includes Trail::Skin::PIONEER.decoration_html, %(<div class="frontier" aria-hidden="true">)
    assert_includes Trail::Skin::PIONEER.scripts, %(getElementById("frontier-props"))
    assert_includes Trail::Skin::PIONEER.css, '--scenery-moon: url('
    assert_empty Trail::Skin::GUIDE.decoration_html
    refute_includes Trail::Skin::GUIDE.css, '--scenery-'
  end

  def test_pioneer_draws_every_status_and_the_guide_lights_only_the_active_phase
    Trail::Phase::STATUSES.each do |status|
      assert_equal Trail::Sprites.for(status), Trail::Skin::PIONEER.sprite_for(status), status
    end
    assert_equal({ 'active' => Trail::Sprites::LANTERN_LIT },
                 Trail::Phase::STATUSES.to_h { |status| [status, Trail::Skin::GUIDE.sprite_for(status)] }.compact)
  end

  def test_guide_owns_the_masthead_facade_and_the_empty_board_sprig
    assert_equal Trail::Facade::SVG, Trail::Skin::GUIDE.masthead_html
    assert Trail::Skin::GUIDE.empty_html.start_with?(%(<svg class="sprig" data-skin="guide"))
    assert_empty Trail::Skin::PIONEER.masthead_html
    assert_empty Trail::Skin::PIONEER.empty_html
  end

  def test_each_skin_paves_and_anchors_its_trail
    guide = Trail::Assets.read('guide.css')
    pioneer = Trail::Assets.read('pioneer.css')

    assert_equal Trail::Paving::COBBLES, Trail::Skin::GUIDE.paving
    assert_equal Trail::Paving::DIRT, Trail::Skin::PIONEER.paving
    assert_includes guide, '.trail-path path { stroke: url(#paving-guide); stroke-width: 12px; }'
    assert_includes guide, '.pave-cobble { fill: var(--cobble); }'
    assert_includes pioneer, '.trail-path path { stroke: url(#paving-pioneer); stroke-width: var(--trail-width); }'
    assert_includes pioneer, "--trail-course: 4;\n    --trail-anchor: ground;"
    assert_includes Trail::Skin::PIONEER.css, %(--paving: url("#{Trail::Paving::DIRT.to_data_uri}"))
    assert_includes pioneer, "border-bottom: var(--trail-width) solid transparent;"
  end

  def test_pioneer_drops_its_dashed_connectors_only_with_js
    pioneer = Trail::Assets.read('pioneer.css')

    assert_includes pioneer, '  .phases > li:not(:last-child)::after {'
    assert_includes pioneer, '  &[data-js] .phases > li::after { background: none; }'
  end

  def test_guide_folds_the_camp_onto_the_trail_only_with_js
    css = Trail::Assets.read('guide.css')
    camp = css[/^  &\[data-js\] \.camp \{.*?\}/m]

    assert_includes camp, 'position: absolute;'
    assert_includes camp, 'left: var(--camp-x, 0);'
    assert_includes css, "  &[data-js] .camp .phase-key {\n    position: absolute;"
    assert_includes css, "  .campsite {\n    --status: var(--lantern);"
  end

  def test_camp_sprites_are_the_waiting_wagon_and_the_unlit_lantern
    assert_equal [Trail::Sprites::WAITING, Trail::Sprites::LANTERN_UNLIT], Trail::Skin.camp_sprites
  end

  def test_guide_lantern_flicker_stops_under_reduced_motion
    css = Trail::Assets.read('guide.css')
    reduced = css[/@media \(prefers-reduced-motion: reduce\) \{.*?\}\s*\}/m]

    assert_includes css, 'animation: lantern-flicker'
    assert_match(/^@keyframes lantern-flicker /, css)
    assert_includes reduced, '.sprite--lantern-lit .px-light { animation: none; }'
  end

  def test_pioneer_rules_are_scoped_to_the_pioneer_theme
    css = Trail::Assets.read('pioneer.css')
    top_level = css.lines.grep(/\A\S/).map(&:chomp) - ['}']

    assert_equal ['[data-theme="pioneer"] {', '@keyframes bob {'], top_level
  end

  def test_guide_defines_night_and_paper_tokens_and_color_schemes
    css = Trail::Assets.read('guide.css')
    night = css[/^\[data-theme="night"\] \{.*?^\}/m]
    paper = css[/^\[data-theme="paper"\] \{.*?^\}/m]

    assert_includes night, '--ground: #0f1428;'
    assert_includes night, 'color-scheme: dark;'
    assert_includes paper, '--ground: #f1e9d6;'
    assert_includes paper, 'color-scheme: light;'
    assert_includes paper, '--pane: #5c5048;'
    assert_includes css, '.facade-window { fill: var(--pane); }'
    tokens = ->(block) { block.scan(/--([\w-]+):/).flatten }
    assert_equal tokens.(night), tokens.(paper)
  end

  def test_guide_has_square_corners_and_no_shadows_or_gradients
    css = Trail::Assets.read('guide.css')

    refute_includes css, 'box-shadow'
    refute_includes css, 'gradient'
    assert_equal ['0'], css.scan(/border-radius:\s*([^;]+);/).flatten.uniq
  end

  def test_guide_frames_done_phases_in_sage_like_pioneer
    guide = Trail::Assets.read('guide.css')

    assert_includes guide, '.phase--done { --status: var(--sage); }'
    assert_includes guide, '.phase--done .phase-status { color: var(--sage); }'
    assert_includes Trail::Assets.read('pioneer.css'), '.phase--done { --status: var(--sage); }'
  end

  def test_guide_colours_routes_by_category
    css = Trail::Assets.read('guide.css')

    assert_includes css, '.route--main { --route: var(--sage); }'
    assert_includes css, '.route--side { --route: var(--powder); }'
  end

  def test_fonts_url_combines_every_skins_families_in_order
    url = Trail::Skin.fonts_url

    assert url.start_with?('https://fonts.googleapis.com/css2?family=Anton&')
    assert_includes url, 'family=IBM+Plex+Mono:wght@400;600&family=IBM+Plex+Sans:wght@400;600'
    assert_includes url, 'family=Press+Start+2P&family=VT323&display=swap'
  end
end
