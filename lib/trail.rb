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

  # Optional extra path (e.g. a web server's root) that every write also publishes trail.html to.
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
require_relative 'trail/labels'
require_relative 'trail/html'
require_relative 'trail/sprites'
require_relative 'trail/paving'
require_relative 'trail/starfield'
require_relative 'trail/scenery'
require_relative 'trail/assets'
require_relative 'trail/facade'
require_relative 'trail/skin'
require_relative 'trail/phase_status'
require_relative 'trail/track_html'
require_relative 'trail/toc_html'
require_relative 'trail/renderer'
require_relative 'trail/store'
require_relative 'trail/commands'
require_relative 'trail/cli'
