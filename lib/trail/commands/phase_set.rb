module Trail
  module Commands
    class PhaseSet
      include Mutation

      USAGE = "phase set TRACK KEY [--title TITLE] [--status STATUS]"

      def self.build(argv, context)
        positionals, options = Arguments.parse(argv, USAGE, arity: 2) do |opts, parsed|
          opts.on("--title TITLE") { |value| parsed[:title] = value }
          opts.on("--status STATUS") { |value| parsed[:status] = value }
        end
        raise Error, "nothing to change; pass --title and/or --status" if options.empty?

        track_id, key = positionals
        new(track_id: track_id, key: key, now: context.now, **options)
      end

      def initialize(track_id:, key:, now:, title: nil, status: nil)
        @track_id = track_id
        @key = key
        @now = now
        @title = title
        @status = status
      end

      def call(board)
        track = board.track!(@track_id)
        phase = track.phase!(@key)
        phase.title = @title if @title
        phase.status = @status if @status
        track.touch(@now.call)
        "#{track.id} phase #{phase.key}: #{phase.title} [#{phase.status}]"
      end
    end
  end
end
