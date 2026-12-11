require_relative "trail_helper"

class TrailDomainTest < TrailTest
  def test_board_refuses_duplicate_track_id
    board = Trail::Board.new
    board.add_track(Trail::Track.new(id: "a", name: "A"))

    assert_raises(Trail::Error) { board.add_track(Trail::Track.new(id: "a", name: "Again")) }
  end

  def test_board_refuses_unknown_track
    error = assert_raises(Trail::Error) { Trail::Board.new.track!("nope") }
    assert_match(/no track "nope"/, error.message)
  end

  def test_track_refuses_non_slug_id
    assert_raises(Trail::Error) { Trail::Track.new(id: "Billing API", name: "Billing API") }
  end

  def test_track_refuses_blank_name
    assert_raises(Trail::Error) { Trail::Track.new(id: "a", name: " ") }
  end

  def test_track_refuses_duplicate_phase_key
    track = Trail::Track.new(id: "a", name: "A")
    track.add_phase(Trail::Phase.new(key: "1", title: "One"))

    assert_raises(Trail::Error) { track.add_phase(Trail::Phase.new(key: "1", title: "Again")) }
  end

  def test_track_touch_records_iso_timestamp
    track = Trail::Track.new(id: "a", name: "A")
    track.touch(NOW)

    assert_equal "2026-11-20T10:00:00-06:00", track.updated_at
  end

  def test_track_route_defaults_to_main_including_older_records
    track = Trail::Track.new(id: "a", name: "A")

    assert_equal "main", track.route
    assert_equal "main", Trail::Track.from_h(track.to_h.except("route")).route
  end

  def test_track_route_round_trips_and_labels_side_routes
    track = Trail::Track.from_h(Trail::Track.new(id: "a", name: "A", route: "side").to_h)

    assert_predicate track, :side?
    assert_equal "active, side", track.status_label
  end

  def test_track_loads_legacy_cutoff_route_as_side
    hash = Trail::Track.new(id: "a", name: "A").to_h.merge("route" => "cutoff")
    track = Trail::Track.from_h(hash)

    assert_equal "side", track.route
    assert_equal "side", track.to_h["route"]
  end

  def test_track_refuses_cutoff_route_by_name
    error = assert_raises(Trail::Error) { Trail::Track.new(id: "a", name: "A", route: "cutoff") }
    assert_match(/track route "cutoff" is now "side"/, error.message)
  end

  def test_track_refuses_bad_route
    error = assert_raises(Trail::Error) { Trail::Track.new(id: "a", name: "A", route: "detour") }
    assert_match(/expected main, side/, error.message)
  end

  def test_phase_refuses_bad_status
    error = assert_raises(Trail::Error) { Trail::Phase.new(key: "1", title: "One", status: "wip") }
    assert_match(/todo, active, blocked, done, skipped/, error.message)
  end

  def test_phase_refuses_blank_key_and_title
    assert_raises(Trail::Error) { Trail::Phase.new(key: "", title: "One") }
    assert_raises(Trail::Error) { Trail::Phase.new(key: "1", title: nil) }
  end
end
