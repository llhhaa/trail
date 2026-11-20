module Trail
  module Commands
    class TrackRm
      include Mutation

      USAGE = "track rm ID"

      def self.build(argv, _context)
        positionals, = Arguments.parse(argv, USAGE, arity: 1)
        new(id: positionals.first)
      end

      def initialize(id:)
        @id = id
      end

      def call(board)
        track = board.remove_track(@id)
        "removed track #{track.id} (#{track.name})"
      end
    end
  end
end
