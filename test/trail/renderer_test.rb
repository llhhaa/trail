require_relative "trail_helper"

class TrailRendererTest < TrailTest
  def board
    track = Trail::Track.new(id: "billing-api", name: "Billing API")
    track.add_phase(Trail::Phase.new(key: "1", title: "Base", status: "done"))
    track.add_phase(Trail::Phase.new(key: "2", title: "Webhooks", status: "active"))
    track.add_phase(Trail::Phase.new(key: "3", title: "Retries"))
    Trail::Board.new(tracks: [track])
  end

  def html
    @html ||= Trail::Renderer.new.call(board)
  end

  def test_includes_track_name_and_auto_refresh
    assert_includes html, "<h3>Billing API</h3>"
    assert_includes html, %(<meta http-equiv="refresh" content="30">)
  end

  def test_phases_render_in_order
    keys = html.scan(/data-key="([^"]+)"/).flatten

    assert_equal %w[1 2 3], keys
  end

  def test_wagon_sits_on_active_phase_only
    phases = html.scan(%r{<li class="phase[^>]*>.*?</li>}m)

    assert_equal [false, true, false], phases.map { |phase| phase.include?("data-wagon") }
  end

  def test_escapes_html
    track = Trail::Track.new(id: "x", name: "<script>alert('x')</script>")
    out = Trail::Renderer.new.call(Trail::Board.new(tracks: [track]))

    refute_includes out, "<script>alert"
    assert_includes out, "&lt;script&gt;alert(&#39;x&#39;)&lt;/script&gt;"
  end

  def test_empty_board
    assert_includes Trail::Renderer.new.call(Trail::Board.new), "No tracks yet."
  end

  def test_groups_tracks_active_then_parked_then_arrived
    tracks = [
      Trail::Track.new(id: "done-one", name: "Done One", status: "done"),
      Trail::Track.new(id: "parked-one", name: "Parked One", status: "parked"),
      Trail::Track.new(id: "active-one", name: "Active One")
    ]
    out = Trail::Renderer.new.call(Trail::Board.new(tracks: tracks))

    assert_equal %w[active-one parked-one done-one], out.scan(/id="track-([^"]+)"/).flatten
    assert_match(%r{<details class="group group--arrived">\s*<summary>Arrived \(1\)</summary>\s*<section[^>]*id="track-done-one"}, out)
    assert_includes out, %(<span class="camped">camped</span>)
  end

  def test_omits_empty_groups
    out = Trail::Renderer.new.call(board)

    refute_includes out, "Camped"
    refute_includes out, "<details"
  end

  def test_links_prs
    track = Trail::Track.new(id: "x", name: "X")
    phase = Trail::Phase.new(key: "1", title: "One")
    phase.add_pr(Trail::PrRef.parse("https://github.com/acme/widgets/pull/12345"))
    track.add_phase(phase)
    out = Trail::Renderer.new.call(Trail::Board.new(tracks: [track]))

    assert_includes out, %(<a href="https://github.com/acme/widgets/pull/12345">widgets#12345</a>)
  end

  def test_note_and_timestamps_render_as_relative_times
    track = Trail::Track.new(id: "x", name: "X")
    track.write_note("PR 2 in review", NOW)
    track.touch(NOW)
    out = Trail::Renderer.new.call(Trail::Board.new(tracks: [track]))

    assert_includes out, "next: PR 2 in review"
    assert_equal 2, out.scan(%(<time datetime="#{NOW.iso8601}" data-relative>2026-11-20</time>)).size
    assert_includes out, "Intl.RelativeTimeFormat"
  end
end
