require_relative "../trail_helper"

class TrailTrackAddTest < TrailTest
  def test_adds_track_with_validated_plan
    plan = File.join(@home, "x-plan.md")
    File.write(plan, "")

    trail!("track", "add", "x", "--name", "X", "--plan", plan, "--plan", plan)
    assert_equal [plan], store.read.track!("x").plans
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
