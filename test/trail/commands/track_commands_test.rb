require_relative "../trail_helper"

class TrailTrackAddTest < TrailTest
  def test_adds_track_with_validated_plan
    plan = File.join(@home, "x-plan.md")
    File.write(plan, "")

    trail!("track", "add", "x", "--name", "X", "--plan", plan, "--plan", plan)
    assert_equal [plan], store.read.track!("x").plans
  end

  def test_adds_track_on_a_route
    trail!("track", "add", "x", "--name", "X", "--route", "side")

    assert_equal "x: X [active, side] updated 2026-11-20\n", trail!("show", "x")
  end

  def test_refuses_missing_plan_without_writing
    status, _out, err = trail("track", "add", "x", "--name", "X", "--plan", File.join(@home, "nope.md"))

    assert_equal 1, status
    assert_match(/plan .*nope\.md doesn't exist/, err)
    refute File.exist?(store.path)
  end
end

class TrailTrackSetTest < TrailTest
  def setup
    super
    trail!("track", "add", "x", "--name", "X", "--repo", "widgets")
  end

  def test_updates_name_and_status_and_appends_repos_and_plans
    plan = File.join(@home, "x-plan.md")
    File.write(plan, "")

    assert_equal "x: Renamed [parked]\n",
                 trail!("track", "set", "x", "--name", "Renamed", "--status", "parked",
                        "--repo", "widgets", "--repo", "widgets-docs", "--plan", plan)

    track = store.read.track!("x")
    assert_equal %w[widgets widgets-docs], track.repos
    assert_equal [plan], track.plans
  end

  def test_moves_track_between_routes
    assert_equal "x: X [active, side]\n", trail!("track", "set", "x", "--route", "side")
    assert_equal "x: X [active]\n", trail!("track", "set", "x", "--route", "main")
  end

  def test_route_only_change_keeps_updated_at
    later = -> { NOW + 86_400 }
    store.transaction { |board| board.track!("x").touch(NOW) }
    Trail::Commands::TrackSet.new(id: "x", now: later, route: "side").run(store)

    assert_equal NOW.iso8601, store.read.track!("x").updated_at
  end

  def test_refuses_bad_route
    status, _out, err = trail("track", "set", "x", "--route", "detour")

    assert_equal 1, status
    assert_match(/unknown track route "detour"/, err)
  end

  def test_refuses_old_cutoff_route_without_writing
    before = File.read(store.path)
    status, _out, err = trail("track", "set", "x", "--route", "cutoff")

    assert_equal 1, status
    assert_match(/track route "cutoff" is now "side"/, err)
    assert_equal before, File.read(store.path)
  end

  def test_refuses_bad_status
    status, _out, err = trail("track", "set", "x", "--status", "finished")

    assert_equal 1, status
    assert_match(/unknown track status "finished"/, err)
  end

  def test_refuses_nothing_to_change
    status, _out, err = trail("track", "set", "x")

    assert_equal 1, status
    assert_match(/nothing to change/, err)
  end
end

class TrailTrackRmTest < TrailTest
  def test_removes_track
    trail!("track", "add", "x", "--name", "X")

    assert_equal "removed track x (X)\n", trail!("track", "rm", "x")
    assert_empty store.read.tracks
  end

  def test_refuses_unknown_track
    status, _out, err = trail("track", "rm", "x")

    assert_equal 1, status
    assert_match(/no track "x"/, err)
  end
end
