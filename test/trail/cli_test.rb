require_relative "trail_helper"

class TrailCLITest < TrailTest
  def test_track_add_phase_add_and_phase_set_end_to_end
    assert_equal "added track billing-api (Billing API)\n",
                 trail!("track", "add", "billing-api", "--name", "Billing API", "--repo", "widgets", "--repo", "widgets")
    assert_equal "added phase 1 to billing-api\n", trail!("phase", "add", "billing-api", "1", "--title", "Base")
    assert_equal "billing-api phase 1: Base [active]\n",
                 trail!("phase", "set", "billing-api", "1", "--status", "active")

    track = store.read.track!("billing-api")
    assert_equal ["widgets"], track.repos
    assert_equal "active", track.phase!("1").status
    assert_equal NOW.iso8601, track.updated_at
    assert File.exist?(store.html_path)
  end

  def test_show_lists_unfinished_tracks
    plan = File.join(@home, "a-plan.md")
    File.write(plan, "")
    trail!("track", "add", "a", "--name", "A", "--repo", "widgets", "--plan", plan)
    trail!("phase", "add", "a", "1", "--title", "One", "--status", "done")
    trail!("phase", "add", "a", "2", "--title", "Two")
    trail!("pr", "add", "a", "1", "https://github.com/acme/widgets/pull/12345")
    trail!("note", "a", "PR in review")
    trail!("track", "add", "b", "--name", "B")
    trail!("track", "set", "b", "--status", "done")

    assert_equal <<~OUT, trail!("show")
      a: A [active] updated 2026-11-20
        note: PR in review (2026-11-20)
        [done] 1 One (widgets#12345)
        [todo] 2 Two
        repos: widgets
        plan: #{plan}
    OUT
  end

  def test_show_named_track_includes_done_tracks
    trail!("track", "add", "b", "--name", "B")
    trail!("track", "set", "b", "--status", "done")

    assert_equal "b: B [done] updated 2026-11-20\n", trail!("show", "b")
  end

  def test_show_with_no_tracks
    assert_equal "no tracks\n", trail!("show")
  end

  def test_render_and_open
    assert_equal "rendered #{store.html_path}\n", trail!("render")
    assert_equal "opened #{store.html_path}\n", trail!("open")
  end

  def test_unknown_track_exits_1_with_message
    status, out, err = trail("phase", "add", "nope", "1", "--title", "One")

    assert_equal 1, status
    assert_empty out
    assert_equal "trail: no track \"nope\"\n", err
  end

  def test_missing_positional_prints_usage
    status, _out, err = trail("phase", "add", "a")

    assert_equal 1, status
    assert_match(/usage: trail phase add TRACK KEY/, err)
  end

  def test_unknown_option_is_refused
    status, _out, err = trail("track", "add", "a", "--name", "A", "--colour", "red")

    assert_equal 1, status
    assert_match(/invalid option: --colour/, err)
  end

  def test_phase_set_with_nothing_to_change_is_refused
    status, _out, err = trail("phase", "set", "a", "1")

    assert_equal 1, status
    assert_match(/nothing to change/, err)
  end

  def test_unknown_command_is_refused
    status, _out, err = trail("launch")

    assert_equal 1, status
    assert_match(/unknown command "launch"/, err)
  end

  def test_help_prints_usage
    out = trail!("help")

    assert_match(/trail track add ID --name NAME/, out)
  end

  def test_command_help_prints_its_usage_to_out
    status, out, err = trail("phase", "set", "--help")

    assert_equal 0, status
    assert_match(/\Ausage: trail phase set TRACK KEY/, out)
    assert_includes out, "--status STATUS"
    assert_empty err
  end

  def test_version_flag_is_an_invalid_option
    status, out, err = trail("show", "--version")

    assert_equal 1, status
    assert_empty out
    assert_match(/invalid option: --version\nusage: trail show/, err)
  end

  def test_refusal_does_not_write
    trail!("track", "add", "a", "--name", "A")
    before = File.read(store.path)

    trail("phase", "add", "a", "1", "--title", "One", "--status", "wip")
    assert_equal before, File.read(store.path)
  end
end
