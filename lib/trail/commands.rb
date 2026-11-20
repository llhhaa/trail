module Trail
  module Commands
    Context = Struct.new(:now, :opener, keyword_init: true)

    module Arguments
      module_function

      def parse(argv, usage, arity:)
        options = {}
        parser = OptionParser.new do |opts|
          opts.banner = "usage: trail #{usage}"
          yield opts, options if block_given?
        end
        positionals = parser.parse(argv)
        raise Error, "usage: trail #{usage}" unless arity === positionals.size

        [positionals, options]
      rescue OptionParser::ParseError => e
        raise Error, "#{e.message}\nusage: trail #{usage}"
      end
    end

    module Mutation
      def run(store)
        store.transaction { |board| call(board) }
      end
    end
  end
end

require_relative "commands/track_add"
require_relative "commands/track_set"
require_relative "commands/track_rm"
require_relative "commands/phase_add"
require_relative "commands/phase_set"
require_relative "commands/phase_rm"
require_relative "commands/advance"
require_relative "commands/pr_add"
require_relative "commands/pr_rm"
require_relative "commands/note"
require_relative "commands/show"
require_relative "commands/render"
require_relative "commands/open"
