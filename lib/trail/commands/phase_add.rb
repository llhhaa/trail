module Trail
  module Commands
    class PhaseAdd
      include Mutation

      USAGE = "phase add TRACK KEY --title TITLE [--after KEY] [--status STATUS]"

      def self.build(argv, context)
        positionals, options = Arguments.parse(argv, USAGE, arity: 2) do |opts, parsed|
          opts.on("--title TITLE") { |value| parsed[:title] = value }
          opts.on("--after KEY") { |value| parsed[:after] = value }
          opts.on("--status STATUS") { |value| parsed[:status] = value }
        end
        track_id, key = positionals
        new(track_id: track_id, key: key, now: context.now, **options)
      end

      def initialize(track_id:, key:, now:, title: nil, after: nil, status: "todo")
        @track_id = track_id
        @key = key
        @now = now
        @title = title
        @after = after
        @status = status
      end

      def call(board)
        track = board.track!(@track_id)
        track.add_phase(Phase.new(key: @key, title: @title, status: @status), after: @after)
        track.touch(@now.call)
        "added phase #{@key} to #{track.id}"
      end
    end
  end
end
