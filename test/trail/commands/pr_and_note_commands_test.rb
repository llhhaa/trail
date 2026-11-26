require_relative "../trail_helper"

class TrailPrAddTest < TrailTest
  URL = "https://github.com/acme/widgets/pull/12345".freeze

  def setup
    super
    trail!("track", "add", "x", "--name", "X")
    trail!("phase", "add", "x", "2", "--title", "Two")
    trail!("phase", "add", "x", "3", "--title", "Three")
  end

  def test_adds_pr_and_allows_it_on_several_phases
    assert_equal "added widgets#12345 to x phase 2\n", trail!("pr", "add", "x", "2", URL)
    trail!("pr", "add", "x", "3", "#{URL}/files")

    track = store.read.track!("x")
    assert_equal [["widgets#12345"], ["widgets#12345"]], track.phases.map { |phase| phase.prs.map(&:label) }
  end

  def test_same_pr_twice_on_one_phase_is_a_no_op
    trail!("pr", "add", "x", "2", URL)

    assert_equal "widgets#12345 is already on x phase 2\n", trail!("pr", "add", "x", "2", URL)
    assert_equal 1, store.read.track!("x").phase!("2").prs.size
  end

  def test_refuses_non_pr_url
    status, _out, err = trail("pr", "add", "x", "2", "https://github.com/acme/widgets/issues/1")

    assert_equal 1, status
    assert_match(/not a GitHub pull request URL/, err)
  end
end

class TrailPrRmTest < TrailTest
  URL = "https://github.com/acme/widgets/pull/12345".freeze

  def setup
    super
    trail!("track", "add", "x", "--name", "X")
    trail!("phase", "add", "x", "2", "--title", "Two")
  end

  def test_removes_pr
    trail!("pr", "add", "x", "2", URL)

    assert_equal "removed widgets#12345 from x phase 2\n", trail!("pr", "rm", "x", "2", URL)
    assert_empty store.read.track!("x").phase!("2").prs
  end

  def test_refuses_pr_not_on_phase
    status, _out, err = trail("pr", "rm", "x", "2", URL)

    assert_equal 1, status
    assert_match(/no PR widgets#12345/, err)
  end
end

class TrailNoteTest < TrailTest
  def setup
    super
    trail!("track", "add", "x", "--name", "X")
  end

  def test_overwrites_note_and_stamps_it
    trail!("note", "x", "first")

    assert_equal "x note: PR 2 in review\n", trail!("note", "x", "PR 2 in review")
    track = store.read.track!("x")
    assert_equal "PR 2 in review", track.note
    assert_equal NOW.iso8601, track.note_at
  end

  def test_refuses_long_note
    status, _out, err = trail("note", "x", "a" * 161)

    assert_equal 1, status
    assert_match(/161 characters; the limit is 160/, err)
  end

  def test_note_limit_ignores_surrounding_whitespace
    trail!("note", "x", "  #{'a' * 160}\n")

    assert_equal "a" * 160, store.read.track!("x").note
  end

  def test_refuses_multiline_and_blank_notes
    assert_equal 1, trail("note", "x", "one\ntwo").first
    assert_equal 1, trail("note", "x", "  ").first
  end
end

class TrailUpdatedAtTest < TrailTest
  def test_every_track_mutation_touches_updated_at
    trail!("track", "add", "x", "--name", "X")
    trail!("phase", "add", "x", "1", "--title", "One")
    commands = [
      %w[track set x --name Y],
      %w[phase add x 2 --title Two],
      %w[phase set x 2 --status active],
      %w[advance x],
      %w[pr add x 1 https://github.com/a/b/pull/1],
      %w[pr rm x 1 https://github.com/a/b/pull/1],
      %w[note x hello],
      %w[phase rm x 2]
    ]

    commands.each do |argv|
      reset_updated_at
      trail!(*argv)
      assert_equal NOW.iso8601, store.read.track!("x").updated_at, argv.join(" ")
    end
  end

  private

  def reset_updated_at
    data = JSON.parse(File.read(store.path))
    data["tracks"].each { |track| track["updated_at"] = nil }
    File.write(store.path, JSON.generate(data))
  end
end
