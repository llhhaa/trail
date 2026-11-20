require "minitest/autorun"
require "stringio"
require "tmpdir"

$LOAD_PATH.unshift File.expand_path("../../lib", __dir__)
require "trail"

class TrailTest < Minitest::Test
  NOW = Time.new(2026, 11, 20, 10, 0, 0, "-06:00")

  def setup
    @home = Dir.mktmpdir("trail")
  end

  def teardown
    FileUtils.rm_rf(@home)
  end

  def store
    @store ||= Trail::Store.new(home: @home)
  end

  def trail(*argv)
    out = StringIO.new
    err = StringIO.new
    context = Trail::Commands::Context.new(now: -> { NOW }, opener: ->(_path) { true })
    status = Trail::CLI.new(argv, store: store, out: out, err: err, context: context).run
    [status, out.string, err.string]
  end

  def trail!(*argv)
    status, out, err = trail(*argv)
    assert_equal 0, status, "trail #{argv.join(' ')} failed: #{err}"
    out
  end
end
