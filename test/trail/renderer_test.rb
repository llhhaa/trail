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
    assert_includes html, "<h2>Billing API</h2>"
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

    refute_includes out, "<script>"
    assert_includes out, "&lt;script&gt;alert(&#39;x&#39;)&lt;/script&gt;"
  end

  def test_empty_board
    assert_includes Trail::Renderer.new.call(Trail::Board.new), "No tracks yet."
  end
end
