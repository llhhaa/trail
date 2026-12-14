require_relative 'trail_helper'

class TrailRendererTest < TrailTest
  def board
    track = Trail::Track.new(id: 'billing-api', name: 'Billing API')
    track.add_phase(Trail::Phase.new(key: '1', title: 'Base', status: 'done'))
    track.add_phase(Trail::Phase.new(key: '2', title: 'Webhooks', status: 'active'))
    track.add_phase(Trail::Phase.new(key: '3', title: 'Retries'))
    Trail::Board.new(tracks: [track])
  end

  def html
    @html ||= Trail::Renderer.new.call(board)
  end

  def said(pioneer, guide)
    %(<span class="say say--pioneer">#{pioneer}</span><span class="say say--guide">#{guide}</span>)
  end

  def test_includes_track_name_and_auto_refresh
    assert_includes html, '<h4>Billing API</h4>'
    assert_includes html, %(<noscript><meta http-equiv="refresh" content="30"></noscript>)
    assert_includes html, 'location.reload()'
  end

  def test_ox_favicon
    assert_includes html, %(<link rel="icon" type="image/svg+xml" href="#{Trail::Sprites::OX.to_data_uri}">)
  end

  def test_phases_render_in_order
    keys = html.scan(/data-key="([^"]+)"/).flatten

    assert_equal %w[1 2 3], keys
  end

  def test_each_phase_renders_its_status_landmark
    statuses = Trail::Phase::STATUSES
    track = Trail::Track.new(id: 'x', name: 'X')
    statuses.each_with_index do |status, i|
      track.add_phase(Trail::Phase.new(key: i.to_s, title: status, status: status))
    end
    phases = Trail::Renderer.new.call(Trail::Board.new(tracks: [track])).scan(%r{<li class="phase[^>]*>.*?</li>}m)

    expected = statuses.map { |status| Trail::Sprites.for(status).name }
    assert_equal(expected, phases.map { |phase| phase[/sprite--(\w+)/, 1] })
  end

  def test_wagon_appears_once_per_active_phase
    track = Trail::Track.new(id: 'x', name: 'X')
    track.add_phase(Trail::Phase.new(key: '1', title: 'One', status: 'active'))
    track.add_phase(Trail::Phase.new(key: '2', title: 'Two', status: 'active'))
    track.add_phase(Trail::Phase.new(key: '3', title: 'Three'))
    out = Trail::Renderer.new.call(Trail::Board.new(tracks: [track]))
    phases = out.scan(%r{<li class="phase[^>]*>.*?</li>}m)

    assert_equal([1, 1, 0], phases.map { |phase| phase.scan('sprite--wagon').size })
    assert_equal 2, out.scan(%(<svg class="sprite sprite--wagon")).size
  end

  def items_for(*statuses)
    track = Trail::Track.new(id: 'x', name: 'X')
    statuses.each_with_index do |status, i|
      track.add_phase(Trail::Phase.new(key: (i + 1).to_s, title: status, status: status))
    end
    out = Trail::Renderer.new.call(Trail::Board.new(tracks: [track]))
    out.scan(/<li class="(phase|camp)[^"]*"(?: data-key="(\d+)")?/).map { |kind, key| kind == 'camp' ? 'camp' : key }
  end

  def test_waiting_wagon_camps_before_first_unfinished_phase_when_none_active
    assert_equal %w[1 2 camp 3 4], items_for('done', 'skipped', 'todo', 'todo')
    assert_equal %w[1 camp 2 3], items_for('done', 'blocked', 'todo')
    assert_equal %w[camp 1], items_for('todo')
  end

  def test_no_waiting_wagon_when_a_phase_is_active_or_all_finished
    assert_equal %w[1 2 3], items_for('done', 'active', 'todo')
    assert_equal %w[1 2], items_for('done', 'skipped')
  end

  def test_waiting_wagon_is_labelled_and_does_not_bob
    out = Trail::Renderer.new.call(Trail::Board.new(tracks: [Trail::Track.new(id: 'x', name: 'X',
                                                                              phases: [Trail::Phase.new(key: '1', title: 'One')])]))

    assert_includes out, %(aria-label="Wagon: waiting")
    refute_includes out, %(class="sprite sprite--wagon")
  end

  def test_progress_counts_done_phases_excluding_skipped
    track = Trail::Track.new(id: 'x', name: 'X')
    %w[done done skipped active todo].each_with_index do |status, i|
      track.add_phase(Trail::Phase.new(key: i.to_s, title: 'T', status: status))
    end
    out = Trail::Renderer.new.call(Trail::Board.new(tracks: [track]))

    assert_includes out, %(<p class="progress">2 of 4 done</p>)
    refute_includes Trail::Renderer.new.call(Trail::Board.new(tracks: [Trail::Track.new(id: 'y', name: 'Y')])),
                        %(class="progress")
  end

  def test_phase_titles_break_at_identifier_boundaries
    track = Trail::Track.new(id: 'x', name: 'X')
    track.add_phase(Trail::Phase.new(key: '1',
                                     title: 'IntegrationConnectionsQuery GET /billing/ai/x connected_apps v1.2 <A&B>'))
    out = Trail::Renderer.new.call(Trail::Board.new(tracks: [track]))

    assert_includes out,
                    'Integration<wbr>Connections<wbr>Query GET /billing<wbr>/ai<wbr>/x connected_<wbr>apps v1<wbr>.2 &lt;A&amp;B&gt;'
  end

  def test_draws_the_trail_with_every_skins_paving_once
    assert_includes html, 'trail.classList.add("trail-path")'
    assert_includes html, 'ResizeObserver'
    refute_includes html, 'row-end'
    assert_equal 1, html.scan('<svg class="pavings"').size
    assert_equal %w[paving-pioneer paving-guide], html.scan(/<pattern id="(paving-[\w-]+)"/).flatten
  end

  def test_keeps_arrived_and_frontier_steady_across_auto_refresh
    assert_includes html, 'trail:details:'
    assert_includes html, 'trail:frontier-seed'
    assert_equal 2, html.scan('"trail:auto-refresh"').size, 'auto-refresh should signal the frontier to keep its seed'
    assert_equal 1, html.scan('Math.random()').size, 'only the frontier seed should be unseeded'
  end

  def test_sprites_are_labelled_for_screen_readers
    assert_includes html, %(role="img" aria-label="Wagon: in progress")
    assert_includes html, %(aria-label="Flag: done")
  end

  def test_includes_theme_fonts_and_reduced_motion_guard
    assert_includes html, 'family=Press+Start+2P&family=VT323'
    assert_includes html, 'prefers-reduced-motion: reduce'
  end

  def test_night_is_the_default_view_without_js
    assert_includes html, %(<html lang="en" data-theme="night" data-themes="night paper pioneer">)
    assert_includes html, 'html:not([data-js]) .theme-toggle { display: none; }'
  end

  def test_theme_boot_script_runs_in_head_before_styles
    head = html[%r{<head>.*?</head>}m]
    boot = head.index('root.dataset.js')

    assert boot, 'theme boot script should be in <head>'
    assert_operator boot, :<, head.index('<style>')
    assert_includes head, 'new URLSearchParams(location.search).get("theme")'
    assert_includes head, '"trail:theme"'
  end

  def test_masthead_has_only_the_title_and_skin_art
    masthead = html[%r{<header class="masthead">.*?</header>}m]

    assert_match(%r{\A<header class="masthead">\s*<h1>Trail</h1>\s*<svg class="facade"}, masthead)
    refute_includes masthead, 'theme-toggle'
    refute_includes html, 'signature'
  end

  def test_pioneer_hides_the_active_heading_from_sight_but_not_from_screen_readers
    out = Trail::Renderer.new.call(Trail::Board.new(tracks: [Trail::Track.new(id: 'a', name: 'A'),
                                                             Trail::Track.new(id: 'p', name: 'P', status: 'parked')]))
    pioneer = Trail::Assets.read('pioneer.css')

    assert_includes out, %(<section class="group group--active">\n  <h2>#{said('On the trail', 'Active')}</h2>)
    assert_includes out, %(<section class="group group--parked">\n  <h2>#{said('Camped', 'Parked')}</h2>)
    assert_match(/\.group--active > h2 \{[^}]*clip-path: inset\(50%\);/, pioneer)
    refute_match(/\.group--active > h2 \{[^}]*display: none/, pioneer)
  end

  def test_sidebar_holds_an_icon_button_per_theme_above_the_toc
    sidebar = html[%r{<aside class="sidebar">.*?</aside>}m]
    choices = sidebar.scan(/data-theme-choice="(\w+)" aria-pressed="(\w+)" title="(\w+)"><svg class="sprite sprite--icon-(\w+)"/)

    assert html.index('<aside class="sidebar">') < html.index('<main>')
    assert_match(%r{<div class="theme-toggle" role="group" aria-label="View">.*</div>\s*<nav class="toc"}m, sidebar)
    assert_equal [%w[night true Night night], %w[paper false Paper paper], %w[pioneer false Pioneer pioneer]], choices
    assert_includes sidebar, %(role="img" aria-label="Night")
  end

  def test_base_css_alone_places_the_sidebar_and_sizes_the_toggle
    base = Trail::Assets.read('base.css')

    assert_includes base, '.sidebar { grid-area: 1 / 2; position: sticky; top: 2.5rem;'
    assert_includes base, "  width: 44px;\n  height: 44px;\n"
    [Trail::Assets.read('pioneer.css'), Trail::Assets.read('guide.css')].each do |css|
      refute_match(/grid-template-columns: minmax\(0, 80rem\)|position: sticky/, css)
      refute_match(/body \{[^}]*\bpadding:/, css)
      refute_match(/\.theme-toggle( button)? \{[^}]*\b(width|height|padding|gap|font):/, css)
    end
  end

  def test_toggle_saves_the_choice_and_announces_it
    assert_includes html, 'localStorage'
    assert_includes html, 'sessionStorage'
    assert_includes html, 'new CustomEvent("trail:theme"'
    assert_includes html, 'window.addEventListener("trail:theme", function placeOnFirstShow()'
  end

  def test_includes_guide_fonts_and_both_skins_styles
    assert_includes html, 'family=Anton&family=IBM+Plex+Mono'
    assert_includes html, '[data-theme="pioneer"] {'
    assert_includes html, '[data-theme="night"] {'
    assert_includes html, '[data-theme="paper"] {'
  end

  def test_phases_carry_a_status_word_except_todo
    track = Trail::Track.new(id: 'x', name: 'X')
    Trail::Phase::STATUSES.each_with_index do |status, i|
      track.add_phase(Trail::Phase.new(key: i.to_s, title: status, status: status))
    end
    phases = Trail::Renderer.new.call(Trail::Board.new(tracks: [track])).scan(%r{<li class="phase[^>]*>.*?</li>}m)
    words = phases.map { |phase| phase[%r{<p class="phase-key">[^<]*</p>\s*<p class="phase-status">([^<]+)</p>}, 1] }

    assert_equal [nil, 'NOW', 'BLOCKED', 'Done', 'Skipped'], words
  end

  def test_camp_says_waiting_in_pioneer_and_resume_here_in_the_guide
    track = Trail::Track.new(id: 'x', name: 'X', phases: [Trail::Phase.new(key: '1', title: 'One')])
    camp = Trail::Renderer.new.call(Trail::Board.new(tracks: [track]))[%r{<li class="camp">.*?</li>}m]

    assert_includes camp, %(<p class="phase-key">#{said('Waiting', 'RESUME HERE')}</p>)
  end

  def test_empty_board_says_it_in_each_skin
    out = Trail::Renderer.new.call(Trail::Board.new)

    assert_includes out, %(<p class="empty">#{said('No tracks yet.', 'No tracks')} Add one with <code>)
  end

  def test_css_shows_only_the_active_skins_copy_and_pioneer_hides_status_words
    assert_includes html, %([data-theme="pioneer"] .say--guide,\n:is([data-theme="night"], [data-theme="paper"]) .say--pioneer { display: none; })
    assert_includes Trail::Assets.read('pioneer.css'), '  .phase-status { display: none; }'
  end

  def test_active_phase_carries_the_wagon_then_the_lit_lantern
    track = Trail::Track.new(id: 'x', name: 'X')
    Trail::Phase::STATUSES.each_with_index do |status, i|
      track.add_phase(Trail::Phase.new(key: i.to_s, title: status, status: status))
    end
    phases = Trail::Renderer.new.call(Trail::Board.new(tracks: [track])).scan(%r{<li class="phase[^>]*>.*?</li>}m)
    slots = phases.map { |phase| phase[%r{<div class="sprite-slot">(.*?)</div>}m, 1].scan(/sprite--([\w-]+)/).flatten }

    assert_equal [%w[signpost], %w[wagon lantern-lit], %w[river], %w[flag], %w[tracks]], slots
  end

  def test_camp_carries_the_waiting_wagon_and_the_unlit_lantern
    track = Trail::Track.new(id: 'x', name: 'X', phases: [Trail::Phase.new(key: '1', title: 'One')])
    camp = Trail::Renderer.new.call(Trail::Board.new(tracks: [track]))[%r{<li class="camp">.*?</li>}m]

    assert_equal %w[wagon-waiting lantern-unlit], camp.scan(/class="sprite sprite--([\w-]+)"/).flatten
    assert_includes camp, %(aria-label="Lantern: resume here")
  end

  def test_css_shows_only_the_active_skins_art
    assert_includes html,
                    %([data-theme="pioneer"] :is(.sprite, .facade, .sprig)[data-skin="guide"],\n:is([data-theme="night"], [data-theme="paper"]) .sprite[data-skin="pioneer"] { display: none; })
  end

  def test_masthead_carries_the_facade_once_after_the_title
    masthead = html[%r{<header class="masthead">.*?</header>}m]

    assert_equal 1, html.scan(%(<svg class="facade")).size
    assert_match(%r{</h1>\s*<svg class="facade" data-skin="guide".*</svg>\s*</header>}m, masthead)
  end

  def test_empty_board_shows_the_guide_sprig_beside_its_line
    board = Trail::Renderer.new.call(Trail::Board.new)[%r{<div class="empty-board">.*?</p>\s*</div>}m]

    assert_match(%r{\A<div class="empty-board"><svg class="sprig" data-skin="guide"[^>]*aria-hidden="true"}, board)
    assert_includes board, %(<p class="empty">)
    refute_includes html, %(class="sprig")
  end

  def test_escapes_names_titles_and_notes
    track = Trail::Track.new(id: 'x', name: "<script>alert('x')</script>")
    track.add_phase(Trail::Phase.new(key: '<1>', title: '<b>bold</b> & co'))
    track.write_note(%(<img src=x onerror="y">), NOW)
    out = Trail::Renderer.new.call(Trail::Board.new(tracks: [track]))

    refute_includes out, '<script>alert'
    refute_includes out, '<b>bold'
    refute_includes out, '<img'
    assert_includes out, '&lt;script&gt;alert(&#39;x&#39;)&lt;/script&gt;'
    assert_includes out, %(data-key="&lt;1&gt;")
    assert_includes out, '&lt;b&gt;bold&lt;/b&gt; &amp; co'
    assert_includes out, '&lt;img src=x onerror=&quot;y&quot;&gt;'
  end

  def test_empty_board
    assert_includes Trail::Renderer.new.call(Trail::Board.new), 'No tracks yet.'
  end

  def test_groups_tracks_active_then_parked_then_arrived
    tracks = [
      Trail::Track.new(id: 'done-one', name: 'Done One', status: 'done'),
      Trail::Track.new(id: 'parked-one', name: 'Parked One', status: 'parked'),
      Trail::Track.new(id: 'active-one', name: 'Active One')
    ]
    out = Trail::Renderer.new.call(Trail::Board.new(tracks: tracks))

    assert_equal %w[active-one parked-one done-one], out.scan(/id="track-([^"]+)"/).flatten
    assert_match(
      %r{<details class="group group--arrived" id="arrived">\s*<summary>#{said('Arrived', 'Done')} \(1\)</summary>\s*<section[^>]*id="track-done-one"}, out
    )
    assert_match(%r{<h2>#{said('Camped', 'Parked')}</h2>\s*<section class="track track--parked"}, out)
  end

  def test_toc_links_active_and_parked_tracks_and_the_arrived_group
    tracks = [
      Trail::Track.new(id: 'done-one', name: 'Done One', status: 'done'),
      Trail::Track.new(id: 'parked-one', name: 'Parked One', status: 'parked'),
      Trail::Track.new(id: 'active-one', name: 'Active One')
    ]
    toc = Trail::Renderer.new.call(Trail::Board.new(tracks: tracks))[%r{<nav class="toc".*?</nav>}m]

    assert_equal %w[#track-active-one #track-parked-one #arrived], toc.scan(/href="([^"]+)"/).flatten
    assert_includes toc, %(<a href="#arrived">#{said('Arrived', 'Done')} (1)</a>)
    assert_includes toc, '<ol class="toc-tracks toc-tracks--parked">'
  end

  def route_tracks
    [
      Trail::Track.new(id: 'side-one', name: 'Side One', route: 'side'),
      Trail::Track.new(id: 'parked-side', name: 'Parked Side', status: 'parked', route: 'side'),
      Trail::Track.new(id: 'main-one', name: 'Main One')
    ]
  end

  def test_splits_on_the_trail_into_main_then_side_routes
    out = Trail::Renderer.new.call(Trail::Board.new(tracks: route_tracks))

    assert_equal %w[main-one side-one parked-side], out.scan(/id="track-([^"]+)"/).flatten
    assert_match(%r{<h2>#{said('On the trail', 'Active')}</h2>\s*<section class="route route--main">\s*<h3>#{said('Main roads', 'Main')}</h3>}, out)
    assert_match(%r{<section class="route route--side">\s*<h3>#{said('Passes &amp; cutoffs', 'Side')}</h3>\s*<section[^>]*id="track-side-one"}, out)
    assert_match(%r{<h2>#{said('Camped', 'Parked')}</h2>\s*<section class="track track--parked" id="track-parked-side">\s*<header class="track-head">\s*<h3>}, out)
  end

  def test_omits_empty_route
    refute_includes html, 'Passes &amp; cutoffs'
  end

  def test_toc_lists_active_tracks_under_their_routes
    toc = Trail::Renderer.new.call(Trail::Board.new(tracks: route_tracks))[%r{<nav class="toc".*?</nav>}m]

    assert_equal [said('Main roads', 'Main'), said('Passes &amp; cutoffs', 'Side'), said('Camped', 'Parked')],
                 toc.scan(%r{<p class="toc-group">(.*?)</p>}).flatten
    assert_equal %w[#track-main-one #track-side-one #track-parked-side], toc.scan(/href="([^"]+)"/).flatten
  end

  def test_toc_shows_progress_and_includes_its_script
    toc = html[%r{<nav class="toc".*?</nav>}m]

    assert_includes toc, %(Billing API <span class="toc-progress">1/3</span></a>)
    assert_includes html, 'aria-current'
  end

  def test_toc_escapes_track_names_and_is_omitted_on_empty_board
    track = Trail::Track.new(id: 'x', name: 'A & <B>')
    out = Trail::Renderer.new.call(Trail::Board.new(tracks: [track]))

    assert_includes out, %(<a href="#track-x">A &amp; &lt;B&gt;</a>)
    refute_includes Trail::Renderer.new.call(Trail::Board.new), %(<nav class="toc")
  end

  def test_omits_empty_groups
    out = Trail::Renderer.new.call(board)

    refute_includes out, 'Camped'
    refute_includes out, '<details'
  end

  def test_links_prs
    track = Trail::Track.new(id: 'x', name: 'X')
    phase = Trail::Phase.new(key: '1', title: 'One')
    phase.add_pr(Trail::PrRef.parse('https://github.com/acme/widgets/pull/12345'))
    track.add_phase(phase)
    out = Trail::Renderer.new.call(Trail::Board.new(tracks: [track]))

    assert_includes out, %(<a href="https://github.com/acme/widgets/pull/12345">widgets#12345</a>)
  end

  def test_note_and_timestamps_render_as_relative_times
    track = Trail::Track.new(id: 'x', name: 'X')
    track.write_note('PR 2 in review', NOW)
    track.touch(NOW)
    out = Trail::Renderer.new.call(Trail::Board.new(tracks: [track]))

    assert_includes out, %(<p class="note">PR 2 in review <span class="note-at">)
    assert_equal 2, out.scan(%(<time datetime="#{NOW.iso8601}" data-relative>2026-11-20</time>)).size
    assert_includes out, 'Intl.RelativeTimeFormat'
  end
end
