require_relative "trail_helper"

class TrailStoreTest < TrailTest
  def test_missing_file_reads_as_empty_board
    assert_empty store.read.tracks
  end

  def test_transaction_round_trips_the_board
    store.transaction do |board|
      track = Trail::Track.new(id: "billing-api", name: "Billing API", repos: ["widgets"])
      track.add_phase(Trail::Phase.new(key: "8a", title: "Webhooks", status: "active"))
      board.add_track(track)
    end

    track = store.read.track!("billing-api")
    assert_equal "Billing API", track.name
    assert_equal ["widgets"], track.repos
    assert_equal [["8a", "Webhooks", "active"]], track.phases.map { |phase| [phase.key, phase.title, phase.status] }
  end

  def test_writes_schema_version
    store.transaction { |_board| }

    assert_equal Trail::SCHEMA_VERSION, JSON.parse(File.read(store.path)).fetch("schema_version")
  end

  def test_leaves_no_temp_files_behind
    store.transaction { |_board| }

    assert_empty Dir.glob(File.join(@home, "*.tmp"))
  end

  def test_keeps_previous_version_as_backup
    store.transaction { |board| board.add_track(Trail::Track.new(id: "first", name: "First")) }
    store.transaction { |board| board.add_track(Trail::Track.new(id: "second", name: "Second")) }

    backup = JSON.parse(File.read("#{store.path}.bak"))
    assert_equal ["first"], backup.fetch("tracks").map { |track| track.fetch("id") }
  end

  def test_unchanged_transaction_keeps_the_backup
    store.transaction { |board| board.add_track(Trail::Track.new(id: "first", name: "First")) }
    store.transaction { |board| board.add_track(Trail::Track.new(id: "second", name: "Second")) }
    store.transaction { |_board| }

    backup = JSON.parse(File.read("#{store.path}.bak"))
    assert_equal ["first"], backup.fetch("tracks").map { |track| track.fetch("id") }
  end

  def test_failed_transaction_leaves_the_file_untouched
    store.transaction { |board| board.add_track(Trail::Track.new(id: "first", name: "First")) }
    before = File.read(store.path)

    assert_raises(Trail::Error) do
      store.transaction { |board| board.add_track(Trail::Track.new(id: "first", name: "Dup")) }
    end
    assert_equal before, File.read(store.path)
  end

  def test_transaction_renders_html
    store.transaction { |board| board.add_track(Trail::Track.new(id: "first", name: "First")) }

    assert_includes File.read(store.html_path), "First"
  end

  def test_transaction_publishes_html_to_the_deploy_path
    FileUtils.mkdir_p(File.join(@home, "webroot"))
    deploy = Trail::Store.new(home: @home, deploy_path: File.join(@home, "webroot", "trail.html"))

    deploy.transaction { |board| board.add_track(Trail::Track.new(id: "first", name: "First")) }

    assert_includes File.read(File.join(@home, "webroot", "trail.html")), "First"
  end

  def test_render_publishes_html_to_the_deploy_path
    FileUtils.mkdir_p(File.join(@home, "webroot"))
    deploy = Trail::Store.new(home: @home, deploy_path: File.join(@home, "webroot", "trail.html"))
    deploy.transaction { |board| board.add_track(Trail::Track.new(id: "first", name: "First")) }
    File.delete(File.join(@home, "webroot", "trail.html"))

    deploy.render

    assert_includes File.read(File.join(@home, "webroot", "trail.html")), "First"
  end

  def test_failed_publish_keeps_the_board_write
    deploy = Trail::Store.new(home: @home, deploy_path: File.join(@home, "nowhere", "trail.html"))

    error = assert_raises(Trail::Error) do
      deploy.transaction { |board| board.add_track(Trail::Track.new(id: "first", name: "First")) }
    end
    assert_match(/TRAIL_DEPLOY directory does not exist/, error.message)
    # The board is the source of truth — a publish failure must not roll it back.
    assert_equal "First", deploy.read.track!("first").name
  end

  def test_refuses_unknown_schema_version
    File.write(store.path, JSON.generate("schema_version" => 99, "tracks" => []))

    error = assert_raises(Trail::Error) { store.read }
    assert_match(/schema_version 99/, error.message)
  end

  def test_refuses_corrupt_json
    File.write(store.path, "{")

    error = assert_raises(Trail::Error) { store.read }
    assert_match(/not valid JSON/, error.message)
  end

  def test_refuses_json_missing_a_field
    File.write(store.path, JSON.generate("schema_version" => 1, "tracks" => [{ "id" => "demo", "status" => "active" }]))

    error = assert_raises(Trail::Error) { store.read }
    assert_match(/malformed \(key not found: "name"\); restore it from .*trail\.json\.bak/, error.message)
  end

  def test_refuses_json_with_the_wrong_shape
    phase = { "key" => "1", "title" => "T", "status" => "todo" }
    track = { "id" => "a", "name" => "A", "status" => "active" }
    {
      [] => "trail.json must be an object",
      { "tracks" => "oops" } => "tracks must be a list",
      { "tracks" => nil } => "tracks must be a list",
      { "tracks" => ["oops"] } => "track must be an object",
      { "tracks" => [track.merge("phases" => "oops")] } => "phases must be a list",
      { "tracks" => [track.merge("repos" => "oops")] } => "repos must be a list",
      { "tracks" => [track.merge("phases" => [phase.merge("prs" => "oops")])] } => "prs must be a list",
      { "tracks" => [track.merge("phases" => [phase.merge("prs" => ["oops"])])] } => "pr must be an object"
    }.each do |body, message|
      body = body.merge("schema_version" => 1) if body.is_a?(Hash)
      File.write(store.path, JSON.generate(body))

      error = assert_raises(Trail::Error, body.inspect) { store.read }
      assert_includes error.message, "malformed (#{message}", body.inspect
    end
  end

  def test_concurrent_transactions_keep_every_write
    store.transaction { |board| board.add_track(Trail::Track.new(id: "race", name: "Race")) }

    pids = 8.times.map do |i|
      fork do
        Trail::Store.new(home: @home).transaction do |board|
          board.track!("race").add_phase(Trail::Phase.new(key: i.to_s, title: "Phase #{i}"))
        end
        exit!(0)
      end
    end
    pids.each { |pid| Process.wait(pid) }

    assert_equal (0...8).map(&:to_s).sort, store.read.track!("race").phases.map(&:key).sort
  end
end
