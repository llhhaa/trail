require 'fileutils'
require 'json'
require 'optparse'
require 'time'

module Trail
  SCHEMA_VERSION = 1

  class Error < StandardError; end
  class Help < StandardError; end

  def self.home
    ENV.fetch('TRAIL_HOME') { File.expand_path('~/handoff') }
  end

  # Where the rendered board is additionally published on machines that serve
  # it (a home server: the homepage webroot -> http://example.test/trail.html).
  # Unset everywhere else — the board stays a local file.
  def self.deploy_path
    ENV['TRAIL_DEPLOY']
  end
end

require_relative 'trail/fields'
require_relative 'trail/pr_ref'
require_relative 'trail/plan_path'
require_relative 'trail/phase'
require_relative 'trail/track'
require_relative 'trail/board'
require_relative 'trail/html'
require_relative 'trail/sprites'
require_relative 'trail/starfield'
require_relative 'trail/scenery'
require_relative 'trail/track_html'
require_relative 'trail/toc_html'
require_relative 'trail/renderer'
require_relative 'trail/store'
require_relative 'trail/commands'
require_relative 'trail/cli'
