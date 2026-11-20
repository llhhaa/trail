module Trail
  class CLI
    COMMANDS = {
      %w[track add] => Commands::TrackAdd,
      %w[phase add] => Commands::PhaseAdd,
      %w[phase set] => Commands::PhaseSet,
      %w[show] => Commands::Show,
      %w[render] => Commands::Render,
      %w[open] => Commands::Open
    }.freeze
    HELP = %w[help -h --help].freeze

    def self.default_context
      Commands::Context.new(now: -> { Time.now }, opener: ->(path) { system("open", path) })
    end

    def initialize(argv, store: Store.new, out: $stdout, err: $stderr, context: self.class.default_context)
      @argv = argv
      @store = store
      @out = out
      @err = err
      @context = context
    end

    def run
      return help if @argv.empty? || HELP.include?(@argv.first)

      @out.puts command.run(@store)
      0
    rescue Error => e
      @err.puts "trail: #{e.message}"
      1
    end

    private

    def command
      words, command_class = COMMANDS.find { |prefix, _| @argv.first(prefix.size) == prefix }
      raise Error, "unknown command #{@argv.join(' ').inspect}\n#{usage}" unless command_class

      command_class.build(@argv.drop(words.size), @context)
    end

    def help
      @out.puts usage
      0
    end

    def usage
      "usage:\n#{COMMANDS.values.map { |command_class| "  trail #{command_class::USAGE}" }.join("\n")}"
    end
  end
end
