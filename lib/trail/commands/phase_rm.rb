module Trail
  module Commands
    class PhaseRm
      include Mutation

      USAGE = "phase rm TRACK KEY"

      def self.build(argv, context)
        positionals, = Arguments.parse(argv, USAGE, arity: 2)
        track_id, key = positionals
        new(track_id: track_id, key: key, now: context.now)
      end

      def initialize(track_id:, key:, now:)
        @track_id = track_id
        @key = key
        @now = now
      end

      def call(board)
        track = board.track!(@track_id)
        phase = track.remove_phase(@key)
        track.touch(@now.call)
        "removed phase #{phase.key} (#{phase.title}) from #{track.id}"
      end
    end
  end
end
