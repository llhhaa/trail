require_relative "../trail_helper"

class TrailPhaseAddTest < TrailTest
  def setup
    super
    trail!("track", "add", "x", "--name", "X")
    trail!("phase", "add", "x", "8", "--title", "Eight")
    trail!("phase", "add", "x", "9", "--title", "Nine")
  end

  def test_inserts_after_key
    trail!("phase", "add", "x", "8a", "--title", "Eight A", "--after", "8")

    assert_equal %w[8 8a 9], store.read.track!("x").phases.map(&:key)
  end

  def test_refuses_unknown_after_key
    status, _out, err = trail("phase", "add", "x", "8a", "--title", "Eight A", "--after", "7")

    assert_equal 1, status
    assert_match(/no phase "7"/, err)
  end

  def test_refuses_duplicate_key
    status, _out, err = trail("phase", "add", "x", "8", "--title", "Again")

    assert_equal 1, status
    assert_match(/already has phase "8"/, err)
  end
end

class TrailPhaseRmTest < TrailTest
  def setup
    super
    trail!("track", "add", "x", "--name", "X")
    trail!("phase", "add", "x", "1", "--title", "One")
  end

  def test_removes_phase
    assert_equal "removed phase 1 (One) from x\n", trail!("phase", "rm", "x", "1")
    assert_empty store.read.track!("x").phases
  end

  def test_refuses_unknown_phase
    status, _out, err = trail("phase", "rm", "x", "2")

    assert_equal 1, status
    assert_match(/no phase "2"/, err)
  end
end

class TrailAdvanceTest < TrailTest
  def setup
    super
    trail!("track", "add", "x", "--name", "X")
  end

  def statuses
    store.read.track!("x").phases.map { |phase| [phase.key, phase.status] }.to_h
  end

  def test_finishes_active_and_starts_first_todo
    trail!("phase", "add", "x", "1", "--title", "One", "--status", "active")
    trail!("phase", "add", "x", "2", "--title", "Two", "--status", "blocked")
    trail!("phase", "add", "x", "3", "--title", "Three")

    assert_equal "x: phase 1 done; phase 3 active\n", trail!("advance", "x")
    assert_equal({ "1" => "done", "2" => "blocked", "3" => "active" }, statuses)
  end

  def test_finishes_every_active_phase
    trail!("phase", "add", "x", "1", "--title", "One", "--status", "active")
    trail!("phase", "add", "x", "2", "--title", "Two", "--status", "active")

    assert_equal "x: phases 1, 2 done; no todo phases left\n", trail!("advance", "x")
    assert_equal({ "1" => "done", "2" => "done" }, statuses)
  end

  def test_starts_first_todo_when_nothing_is_active
    trail!("phase", "add", "x", "1", "--title", "One")

    assert_equal "x: phase 1 active\n", trail!("advance", "x")
  end

  def test_refuses_when_nothing_to_advance
    trail!("phase", "add", "x", "1", "--title", "One", "--status", "done")

    status, _out, err = trail("advance", "x")
    assert_equal 1, status
    assert_match(/no active or todo phase/, err)
  end
end
