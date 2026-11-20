module Trail
  module Commands
    class PrAdd
      include Mutation

      USAGE = "pr add TRACK KEY URL"

      def self.build(argv, context)
        positionals, = Arguments.parse(argv, USAGE, arity: 3)
        track_id, key, url = positionals
        new(track_id: track_id, key: key, pr: PrRef.parse(url), now: context.now)
      end

      def initialize(track_id:, key:, pr:, now:)
        @track_id = track_id
        @key = key
        @pr = pr
        @now = now
      end

      def call(board)
        track = board.track!(@track_id)
        phase = track.phase!(@key)
        return "#{@pr.label} is already on #{track.id} phase #{phase.key}" unless phase.add_pr(@pr)

        track.touch(@now.call)
        "added #{@pr.label} to #{track.id} phase #{phase.key}"
      end
    end
  end
end
